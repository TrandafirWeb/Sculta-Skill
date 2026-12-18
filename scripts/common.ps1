# Shared by the Windows PowerShell entry points. No installation or PATH edits.
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Resolve-Sculta {
    param([string]$Binary)
    if ([string]::IsNullOrWhiteSpace($Binary)) {
        $exe = (Get-Command sculta.exe -CommandType Application -ErrorAction Stop).Source
    } else {
        $exe = (Resolve-Path -LiteralPath $Binary -ErrorAction Stop).ProviderPath
    }
    if ([IO.Path]::GetExtension($exe) -ine '.exe' -or -not [IO.File]::Exists($exe)) {
        throw 'Serve il percorso di un eseguibile Sculta nativo attendibile.'
    }
    $version = & $exe --version
    $rc = $LASTEXITCODE
    if ($rc -ne 0 -or ($version -join ' ').Trim() -cne 'sculta 0.4.7') {
        throw "Atteso sculta 0.4.7. Risposta: $version (codice $rc). Verificare lo schema CLI prima di migrare."
    }
    return $exe
}

function New-WorkFolder {
    param([Parameter(Mandatory)][string]$Destination)
    $path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
    if ($path -match '[,\[\]*?]' -or $path -match '[. ]$') { throw "Percorso non supportato: $path" }
    if (Test-Path -LiteralPath $path) { throw "Destinazione gia esistente: $path" }
    $dir = New-Item -ItemType Directory -Path $path -ErrorAction Stop
    return $dir.FullName
}

function Invoke-ScultaJson {
    param([string]$Exe, [string[]]$Arguments)
    $text = & $Exe @Arguments
    $rc = $LASTEXITCODE
    $json = $text -join "`n"
    if ($rc -ne 0) { throw "Sculta $($Arguments[0]) fallito ($rc): $json" }
    if (-not $json) { throw 'Risposta Sculta assente.' }
    $report = ConvertFrom-Json -InputObject $json -ErrorAction Stop
    if ($report.ok -isnot [bool] -or -not $report.ok) { throw "Esito Sculta negativo: $json" }
    return [pscustomobject]@{ Report = $report; Raw = $json }
}

function Write-NewText {
    param([string]$Path, [string]$Text)
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes($Text)
    $stream = [IO.File]::Open($Path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try { $stream.Write($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
}

function Assert-Real {
    param($Number, [string]$Label)
    if (($Number -isnot [double] -and $Number -isnot [long] -and $Number -isnot [int] -and $Number -isnot [decimal]) -or
        [double]::IsNaN($Number) -or [double]::IsInfinity($Number)) { throw "$Label non numerico o non finito" }
}

function Assert-Closed {
    param($Inv, [string]$Label)
    foreach ($flag in 'watertight','consistent_winding') {
        if ($Inv.$flag -isnot [bool] -or -not $Inv.$flag) { throw "$Label - $flag non valido" }
    }
    foreach ($key in 'boundary_edges','non_manifold_edges','non_manifold_verts','degenerate_faces','nan_verts') {
        Assert-Real $Inv.$key "$Label.$key"
        if ($Inv.$key -ne 0) { throw "$Label - $key = $($Inv.$key)" }
    }
    foreach ($key in 'volume','tris') {
        Assert-Real $Inv.$key "$Label.$key"
        if ($Inv.$key -le 0) { throw "$Label - $key deve essere positivo" }
    }
    if ($Inv.size.Count -ne 3) { throw "$Label - size non valida" }
    foreach ($n in $Inv.size) {
        Assert-Real $n "$Label.size"
        if ($n -le 0) { throw "$Label - dimensione non positiva" }
    }
}

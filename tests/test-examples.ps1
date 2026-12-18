# Smoke tests. Writes ONLY to a new test folder; does not launch a game or the user's project.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Workspace,
    [string]$Sculta,
    [string]$Godot,
    [string[]]$Only = @()
)
$root = Split-Path -Parent $PSScriptRoot
$scripts = Join-Path $root 'scripts'
. (Join-Path $scripts 'common.ps1')
$exe = Resolve-Sculta $Sculta
$targetsPath = Join-Path $PSScriptRoot 'targets.json'
$targets = Get-Content -LiteralPath $targetsPath -Raw -Encoding UTF8 | ConvertFrom-Json
$keys = @($targets.PSObject.Properties.Name)
if ($Only.Count -gt 0) {
    foreach ($name in $Only) { if ($name -cnotin $keys) { throw "Esempio sconosciuto: $name" } }
    $keys = @($Only | Select-Object -Unique)
}
$dir = New-WorkFolder $Workspace
if ($Godot) {
    $engine = (Resolve-Path -LiteralPath $Godot).ProviderPath
    if ([IO.Path]::GetExtension($engine) -ine '.exe') { throw 'Usare il binario editor Godot console .exe' }
    $ver = & $engine --headless --version
    $rc = $LASTEXITCODE
    if ($rc -ne 0 -or ($ver -join ' ') -notmatch '^4\.') { throw "Richiesto Godot 4 editor: $ver" }
    Write-Host "Godot $ver"
    $project = New-WorkFolder (Join-Path $dir 'isolated-project')
    Write-NewText (Join-Path $project 'project.godot') "config_version=5`n[application]`nconfig/name=`"Sculta Test`"`n"
    [IO.File]::Copy((Join-Path $scripts 'check-import.gd'), (Join-Path $project 'check-import.gd'), $false)
    [IO.File]::Copy($targetsPath,(Join-Path $project 'targets.json'),$false)
}
$exporter = Join-Path $scripts 'export-glb.ps1'
$validator = Join-Path $scripts 'validate-glb.ps1'
$first = $null
foreach ($name in $keys) {
    $target = $targets.$name
    $params = @{
        Source=(Join-Path $root "examples\$name.sculta"); OutDir=(Join-Path $dir $name)
        Sculta=$exe; SizeXYZ=$target.size_xyz; ExpectedParts=$target.parts; Tolerance=0.002
    }
    if ($name -ceq 'crate') { $params.Camera = Join-Path $root 'examples\camera-crate.json' }
    $outcome = & $exporter @params
    if (-not $outcome.Closed -or -not $outcome.SizesChecked -or -not $outcome.NamesChecked) { throw "Controlli incompleti: $name" }
    if ($null -eq $first) { $first = $outcome }
    Write-Host "OK Sculta: $name - $($outcome.Triangles) triangoli"
    if ($Godot) { [IO.File]::Copy($outcome.GLB,(Join-Path $project "$name.glb"),$false) }
}
# Prove that a size mismatch and overwrite attempt are both rejected.
$blocked = $false
try { $null = & $validator -Glb $first.GLB -Sculta $exe -SizeXYZ 991,992,993 }
catch { if ($_.Exception.Message -notlike 'Dimensione asse *') { throw }; $blocked=$true }
if (-not $blocked) { throw 'Controllo negativo dimensioni fallito' }
$blocked = $false
try { $null = New-WorkFolder $dir }
catch { if ($_.Exception.Message -notlike 'Destinazione gia esistente:*') { throw }; $blocked=$true }
if (-not $blocked) { throw 'Controllo negativo destinazione fallito' }
Write-Host 'OK rifiuto dimensioni errate e cartella esistente'
if ($Godot) {
    $log = & $engine --headless --path $project --import 2>&1
    $rc = $LASTEXITCODE
    $text = $log -join "`n"
    Write-NewText (Join-Path $dir 'import.log') $text
    if ($rc -ne 0 -or $text -match '(?im)^\s*(SCRIPT ERROR|ERROR):') { throw "Import Godot fallito, vedere import.log ($rc)" }
    foreach ($name in $keys) {
        $log = & $engine --headless --path $project --script res://check-import.gd -- "res://$name.glb" res://targets.json 2>&1
        $rc = $LASTEXITCODE
        $text = $log -join "`n"
        Write-NewText (Join-Path $dir "$name.log") $text
        if ($rc -ne 0 -or $text -match '(?im)^\s*(SCRIPT ERROR|ERROR):' -or $text -notmatch '(?m)^SCULTA_IMPORT_OK\s*$') {
            throw "Check Godot fallito: $name ($rc). Leggere il log."
        }
        Write-Host "OK Godot: $name"
    }
} else { Write-Host 'Godot NON ESEGUITO (manca -Godot).' }
Write-Host "Fine: $($keys.Count) esempi. Restano da verificare lint, estetica e gameplay. Directory: $dir"

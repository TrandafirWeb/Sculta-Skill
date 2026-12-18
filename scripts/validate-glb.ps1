# Read only: checks closed solids in standard Y-up GLBs; returns a PowerShell object.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Glb,
    [string]$Sculta,
    [string[]]$ExpectedParts = @(),
    [double[]]$SizeXYZ = @(),
    [double]$Tolerance = 0.001,
    [ValidateRange(0,2147483647)][int]$MaxTriangles = 0,
    [ValidateRange(0,2147483647)][int]$ExpectedCount = 0
)
. (Join-Path $PSScriptRoot 'common.ps1')
$path = (Resolve-Path -LiteralPath $Glb).ProviderPath
if ([IO.Path]::GetExtension($path) -ine '.glb' -or (Get-Item -LiteralPath $path).Length -lt 20) {
    throw 'Richiesto file .glb non vuoto.'
}
Assert-Real $Tolerance 'Tolerance'
if ($Tolerance -lt 0 -or $SizeXYZ.Count -notin @(0,3)) { throw 'Indicare X,Y,Z (metri Sculta) e tolleranza non negativa.' }
foreach ($n in $SizeXYZ) {
    Assert-Real $n 'SizeXYZ'
    if ($n -le 0) { throw 'Dimensione attesa non positiva.' }
}
if ($ExpectedParts.Count -eq 1) { throw 'inspect omette il nome del nodo singolo. Usare -ExpectedCount 1 e verificare il nome in Godot.' }
$exe = Resolve-Sculta $Sculta
$result = Invoke-ScultaJson $exe @('inspect','--json','--unit','m','--yup',$path)
$r = $result.Report
if ($r.unit -cne 'm') { throw 'Unita inattesa.' }
Assert-Closed $r.invariants 'GLB'
$names = @()
$count = 1
if ($null -ne $r.PSObject.Properties['parts']) {
    $count = $r.parts.Count
    if ($count -lt 1) { throw 'Elenco nodi vuoto.' }
    foreach ($part in $r.parts) {
        Assert-Closed $part.invariants $part.name
        $names += [string]$part.name
    }
}
if ($ExpectedCount -and $ExpectedCount -ne $count) { throw "Conteggio parti: attese $ExpectedCount, rilevate $count" }
if ($ExpectedParts.Count -gt 0) {
    if ($ExpectedParts.Count -ne $count -or (Compare-Object -ReferenceObject $ExpectedParts -DifferenceObject $names -CaseSensitive)) {
        throw "Nomi parti: attesi [$ExpectedParts], rilevati [$names]"
    }
}
for ($i=0; $i -lt $SizeXYZ.Count; $i++) {
    if ([math]::Abs($r.invariants.size[$i] - $SizeXYZ[$i]) -gt $Tolerance) {
        throw "Dimensione asse $i fuori tolleranza: attesa $($SizeXYZ[$i]), misurata $($r.invariants.size[$i]) m"
    }
}
if ($MaxTriangles -and $r.invariants.tris -gt $MaxTriangles) { throw "Budget superato: $($r.invariants.tris) > $MaxTriangles" }
[pscustomobject]@{
    GLB=$path; Sculta=$exe; Version='0.4.7'; Parts=$count; Names=$names
    SizeXYZ=$r.invariants.size; Triangles=$r.invariants.tris; Closed=$true
    SizesChecked=($SizeXYZ.Count -eq 3); NamesChecked=($ExpectedParts.Count -gt 0)
    BudgetChecked=($MaxTriangles -gt 0); InspectJson=$result.Raw
}

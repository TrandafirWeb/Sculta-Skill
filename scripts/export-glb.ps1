# Export a self-contained Sculta-Pipe file to a NEW directory outside the game.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Source,
    [Parameter(Mandatory)][string]$OutDir,
    [string]$Sculta,
    [string[]]$ExpectedParts = @(),
    [double[]]$SizeXYZ = @(),
    [double]$Tolerance = 0.001,
    [ValidateRange(0,2147483647)][int]$MaxTriangles = 0,
    [ValidateRange(0,2147483647)][int]$ExpectedCount = 0,
    [ValidateSet('quad','iso','front','back','right','left','top')][string]$View = 'quad',
    [ValidateRange(64,2048)][int]$Pixels = 1024,
    [string]$Camera
)
. (Join-Path $PSScriptRoot 'common.ps1')
$src = (Resolve-Path -LiteralPath $Source).ProviderPath
$stem = [IO.Path]::GetFileNameWithoutExtension($src)
if (-not [IO.File]::Exists($src) -or [IO.Path]::GetExtension($src) -ine '.sculta' -or $stem -notmatch '^[A-Za-z0-9_][A-Za-z0-9_-]*$') {
    throw 'Usare nome semplice ASCII: nome_asset.sculta (cartelle con spazi ammesse).'
}
if ($Camera) {
    if ($stem -ieq 'gameplay-view') { throw 'Nome riservato per la vista aggiuntiva.' }
    $cameraFile = (Resolve-Path -LiteralPath $Camera).ProviderPath
    if ([IO.Path]::GetExtension($cameraFile) -ine '.json') { throw 'Specificare una camera .json.' }
}
$exe = Resolve-Sculta $Sculta
$dir = New-WorkFolder $OutDir
$glb = Join-Path $dir "$stem.glb"
$png = Join-Path $dir "$stem.png"
$snapshot = Join-Path $dir "$stem.sculta"
[IO.File]::Copy($src,$snapshot,$false)
$cmd = @('eval','--strict','--no-fs','--critique','--json','--scene','--out',$glb,
    '--render',$png,'--view',$View.ToLowerInvariant(),'--size',"$Pixels",$snapshot)
$evaluation = Invoke-ScultaJson $exe $cmd
Write-NewText (Join-Path $dir 'eval.json') $evaluation.Raw
foreach ($file in $glb,$png) {
    if ((Get-Item -LiteralPath $file).Length -le 0) { throw "Output vuoto: $file" }
}
$frame = $null
if ($Camera) {
    $frame = Join-Path $dir 'gameplay-view.png'
    $cameraCopy = Join-Path $dir 'camera.json'
    [IO.File]::Copy($cameraFile,$cameraCopy,$false)
    & $exe render --no-fs --strict --scene --camera $cameraCopy --out $frame $snapshot | Out-Host
    $rc = $LASTEXITCODE
    if ($rc -ne 0 -or (Get-Item -LiteralPath $frame).Length -le 0) { throw "Render camera fallito: $rc" }
}
$checks = @{
    Glb=$glb; Sculta=$exe; SizeXYZ=$SizeXYZ; Tolerance=$Tolerance; MaxTriangles=$MaxTriangles
    ExpectedCount=$ExpectedCount; ExpectedParts=$ExpectedParts
}
$summary = & (Join-Path $PSScriptRoot 'validate-glb.ps1') @checks
Write-NewText (Join-Path $dir 'inspect.json') $summary.InspectJson
Write-Host 'Leggere avvisi e contatti in eval.json e OSSERVARE i PNG prima di pubblicare.'
[pscustomobject]@{
    Folder=$dir; GLB=$glb; Preview=$png; GameplayView=$frame; Version=$summary.Version; Binary=$exe
    Parts=$summary.Parts; Names=$summary.Names; SizeXYZ=$summary.SizeXYZ; Triangles=$summary.Triangles
    Strict=$true; Closed=$summary.Closed; SizesChecked=$summary.SizesChecked
    NamesChecked=$summary.NamesChecked; BudgetChecked=$summary.BudgetChecked
    Review='PENDING: lint, immagini, import Godot, gameplay'
}

param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

New-Scheme
Add-Block InputContact ModelClock 0 0 @{ cont_name = 'input:0' }
Add-Block InputContact Buttons 0 80 @{ cont_name = 'input:1' }
$names = @('Cabin','Door','Traction','DoorMotor','K0','K1','K2','K3','K4','KD0','KD1','Waiting','Riding','Delivered','Walked')
for ($i = 0; $i -lt $names.Count; $i++) {
    Add-Block OutputContact ($names[$i]) 400 (32 * $i) @{ cont_name = "out:$i" }
    $property = $blocks[$names[$i]].Node.SelectNodes('custom_props/data') | Where-Object { $_.SelectSingleNode('name').InnerText -eq (Plain 'cont_type') }
    Set-Field $property 'value/index' (Plain 1)
}
foreach ($name in @('ModelClock','Buttons')) {
    $property = $blocks[$name].Node.SelectNodes('custom_props/data') | Where-Object { $_.SelectSingleNode('name').InnerText -eq (Plain 'cont_type') }
    Set-Field $property 'value/index' (Plain 0)
}
for ($i = 0; $i -lt $names.Count; $i++) {
    $source = if ($i -eq 0) { 'ModelClock' } else { 'Buttons' }
    Connect $source 0 ($names[$i]) 0
}
Save-Scheme '11-knuth-elevator' 'interface'

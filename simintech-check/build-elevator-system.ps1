param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

New-Scheme
Add-Block Constant TickRate 0 -96 @{ a = '[1]' }
Add-Block Integrator Clock 144 -96 @{ k = '[1]'; x0 = '[0]' }
Add-Block Constant EmptyMask 0 0 @{ a = '[0]' }
for ($i = 0; $i -lt 10; $i++) {
    Add-Block Button ('Button' + $i) 0 (64 + 48 * $i)
    Set-Property $blocks[('Button' + $i)].Node 'custom_props' 'fixed_button' (Plain 0)
    Add-Block Sum ('Mask' + $i) (144 + 80 * $i) (64 + 48 * $i) @{ a = ('[1,' + (1 -shl $i) + ']') }
}
Add-Block External Elevator 1040 240 @{
    nport = '2'
    outdims = ('[' + ((1..15 | ForEach-Object { '1' }) -join ',') + ']')
    dllnames = 'integr.dll'
    componentnames = 'a1'
}
$node = $blocks.Elevator.Node
$ports = $node.SelectSingleNode('ports')
$prototypes = @{}
foreach ($port in @($ports.SelectNodes('port'))) {
    $prototypes[$port.SelectSingleNode('mode').InnerText] = $port.CloneNode($true)
    [void]$ports.RemoveChild($port)
}
Set-Field $node 'points/value' (Plain '[(1040 , 240),(1064 , 240),(1040 , 168),(1040 , 312)]')
Set-Field $node 'height' (Plain 144)
Set-Property $node 'visual_props' 'Points' (Plain '[(1040 , 240),(1064 , 240),(1040 , 168),(1040 , 312)]')
Set-Property $node 'visual_props' 'Height' (Plain 144)
foreach ($mode in @(0,1)) {
    $size = if ($mode -eq 0) { 2 } else { 15 }
    for ($i = 0; $i -lt $size; $i++) {
        $port = $document.ImportNode($prototypes[(Plain $mode)], $true)
        $y = 240 + 8 * $i - 4 * ($size - 1)
        $x = if ($mode -eq 0) { 1016 } else { 1064 }
        Set-Field $port 'name' (Plain (($i + $(if ($mode -eq 0) { 0 } else { 2 })).ToString()))
        Set-Field $port 'x_glob' (Plain $x)
        Set-Field $port 'y_glob' (Plain $y)
        Set-Field $port 'y' (Plain (Number (($y - 240) / 144)))
        [void]$ports.AppendChild($port)
    }
}
for ($i = 0; $i -lt 8; $i++) { Add-Block Display ('Plot' + $i) 1280 (-80 + 88 * $i) }
Connect TickRate 0 Clock 0
Connect EmptyMask 0 Mask0 0
for ($i = 0; $i -lt 10; $i++) {
    Connect ('Button' + $i) 0 ('Mask' + $i) 1
    if ($i -gt 0) { Connect ('Mask' + ($i - 1)) 0 ('Mask' + $i) 0 }
}
Connect Clock 0 Elevator 0
Connect Mask9 0 Elevator 1
for ($i = 0; $i -lt 15; $i++) {
    $plot = [Math]::Floor($i / 2)
    $port = $i % 2
    Connect Elevator $i ('Plot' + $plot) $port
}
Connect Elevator 11 Plot7 1
Save-Scheme '11-knuth-elevator' 'system'
. (Join-Path $PSScriptRoot 'add-elevator-scene.ps1')

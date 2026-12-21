param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

New-Scheme
Add-Block Button Command 0 0
Add-Block Constant Two 0 64 @{ a = '[2]' }
Add-Block Product Scale 144 16
Add-Block Constant MinusOne 144 96 @{ a = '[-1]' }
Add-Block Sum Direction 280 48
Add-Block LimitedIntegrator Position 416 48 @{ k = '[0.2]'; Ymin = '[0]'; Ymax = '[1]'; x0 = '[0]' }
Add-Block Constant One 416 -80 @{ a = '[1]' }
Add-Block Equal OpenRaw 552 -32
Add-Block Constant Zero 416 144 @{ a = '[0]' }
Add-Block Equal ClosedRaw 552 112
Add-Block Button SensorFailure 416 240
Add-Block Not Healthy 552 240
Add-Block And OpenSensor 688 -32
Add-Block And ClosedSensor 688 112
Add-Block External Controller 848 48 @{
    nport = '3'
    outdims = '[1,1,1,1,1]'
    dllnames = 'integr.dll'
    componentnames = 'a1'
}

$node = $blocks.Controller.Node
$ports = $node.SelectSingleNode('ports')
$prototypes = @{}
foreach ($port in @($ports.SelectNodes('port'))) {
    $prototypes[$port.SelectSingleNode('mode').InnerText] = $port.CloneNode($true)
    [void]$ports.RemoveChild($port)
}
Set-Field $node 'points/value' (Plain '[(848 , 48),(872 , 48),(848 , 16),(848 , 80)]')
Set-Field $node 'height' (Plain 64)
Set-Property $node 'visual_props' 'Points' (Plain '[(848 , 48),(872 , 48),(848 , 16),(848 , 80)]')
Set-Property $node 'visual_props' 'Height' (Plain 64)
foreach ($mode in @(0,1)) {
    $number = if ($mode -eq 0) { 3 } else { 5 }
    for ($index = 0; $index -lt $number; $index++) {
        $port = $document.ImportNode($prototypes[(Plain $mode)], $true)
        $portY = 48 + 8 * $index - 4 * ($number - 1)
        $portX = if ($mode -eq 0) { 824 } else { 872 }
        Set-Field $port 'name' (Plain (($index + $(if ($mode -eq 0) { 0 } else { 3 })).ToString()))
        Set-Field $port 'x_glob' (Plain $portX)
        Set-Field $port 'y_glob' (Plain $portY)
        Set-Field $port 'y' (Plain (Number (($portY - 48) / 64)))
        [void]$ports.AppendChild($port)
    }
}
Add-Block Display PositionPlot 1056 -96
Add-Block Display StatusPlot 1192 160
Connect Command 0 Scale 0
Connect Two 0 Scale 1
Connect Scale 0 Direction 0
Connect MinusOne 0 Direction 1
Connect Direction 0 Position 0
Connect Position 0 OpenRaw 0
Connect One 0 OpenRaw 1
Connect Position 0 ClosedRaw 0
Connect Zero 0 ClosedRaw 1
Connect SensorFailure 0 Healthy 0
Connect OpenRaw 0 OpenSensor 0
Connect Healthy 0 OpenSensor 1
Connect ClosedRaw 0 ClosedSensor 0
Connect Healthy 0 ClosedSensor 1
Connect Command 0 Controller 0
Connect OpenSensor 0 Controller 1
Connect ClosedSensor 0 Controller 2
Connect Position 0 PositionPlot 0
Connect Command 0 PositionPlot 1
Connect Controller 1 StatusPlot 0
Connect Controller 4 StatusPlot 1
Save-Scheme '04-valve-dll' 'system'

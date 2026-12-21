param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

function Add-Subsystem($name, $x, $y, $inputNames, $outputNames) {
    Add-Block Submodel $name $x $y
    $node = $blocks[$name].Node
    $ports = $node.SelectSingleNode('ports')
    $prototypes = @{}
    foreach ($port in @($ports.SelectNodes('port'))) {
        $mode = $port.SelectSingleNode('mode').InnerText
        if (-not $prototypes.ContainsKey($mode)) { $prototypes[$mode] = $port.CloneNode($true) }
        [void]$ports.RemoveChild($port)
    }
    $height = [Math]::Max(32, ([Math]::Max($inputNames.Count, $outputNames.Count) + 1) * 8)
    $half = $height / 2
    $points = '[(' + $x + ' , ' + $y + '),(' + ($x + 24) + ' , ' + $y + '),(' + $x + ' , ' + ($y - $half) + '),(' + $x + ' , ' + ($y + $half) + ')]'
    Set-Field $node 'points/value' (Plain $points)
    Set-Field $node 'height' (Plain (Number $height))
    Set-Property $node 'visual_props' 'Points' (Plain $points)
    Set-Property $node 'visual_props' 'Height' (Plain (Number $height))
    foreach ($mode in @(1,0)) {
        $names = if ($mode -eq 1) { $outputNames } else { $inputNames }
        for ($i = 0; $i -lt $names.Count; $i++) {
            $port = $document.ImportNode($prototypes[(Plain $mode)], $true)
            $portY = $y + (8 * $i) - (4 * ($names.Count - 1))
            $portX = if ($mode -eq 1) { $x + 24 } else { $x - 24 }
            Set-Field $port 'x_glob' (Plain (Number $portX))
            Set-Field $port 'y_glob' (Plain (Number $portY))
            Set-Field $port 'y' (Plain (Number (($portY - $y) / $height)))
            Set-Field $port 'clonable' (Plain 0)
            [void]$ports.AppendChild($port)
        }
    }
}

function Enter-Subsystem($name) {
    $script:outer = @{ Page = $page; Blocks = $blocks; Count = $count }
    $script:page = $blocks[$name].Node.SelectSingleNode('page')
    foreach ($object in @($page.SelectNodes('object'))) { [void]$page.RemoveChild($object) }
    $script:blocks = @{}
    $script:count = 0
}
function Leave-Subsystem {
    $script:page = $outer.Page
    $script:blocks = $outer.Blocks
    $script:count = $outer.Count
}

New-Scheme
Add-Block Button Command 0 0
Add-Block Button SensorFailure 0 96
Add-Subsystem Valve 240 48 @('cmdOpen','failure') @('position','open','closed')
Add-Subsystem Control 512 48 @('cmdOpen','isOpen','isClose') @('OpenAlarm','OpenRun','cmdOpen','CloseRun','CloseAlarm')
Add-Block Display PositionPlot 768 -48
Add-Block Display StatusPlot 896 128
Connect Command 0 Valve 0
Connect SensorFailure 0 Valve 1
Connect Command 0 Control 0
Connect Valve 1 Control 1
Connect Valve 2 Control 2
Connect Valve 0 PositionPlot 0
Connect Valve 1 PositionPlot 1
Connect Control 1 StatusPlot 0
Connect Control 4 StatusPlot 1

Enter-Subsystem Valve
Add-Block PortIn cmdOpen 0 0
Add-Block PortIn failure 0 160
Add-Block Constant Two 0 64 @{ a = '[2]' }
Add-Block Product Scale 144 16
Add-Block Constant MinusOne 144 96 @{ a = '[-1]' }
Add-Block Sum Direction 280 48
Add-Block LimitedIntegrator Position 416 48 @{ k = '[0.2]'; Ymin = '[0]'; Ymax = '[1]'; x0 = '[0]' }
Add-Block Constant One 416 -80 @{ a = '[1]' }
Add-Block Equal OpenRaw 552 -32
Add-Block Constant Zero 416 144 @{ a = '[0]' }
Add-Block Equal ClosedRaw 552 112
Add-Block Not Healthy 552 240
Add-Block And OpenSensor 688 -32
Add-Block And ClosedSensor 688 112
Add-Block PortOut posOut 848 0
Add-Block PortOut isOpen 848 96
Add-Block PortOut isClose 848 192
Connect cmdOpen 0 Scale 0
Connect Two 0 Scale 1
Connect Scale 0 Direction 0
Connect MinusOne 0 Direction 1
Connect Direction 0 Position 0
Connect Position 0 OpenRaw 0
Connect One 0 OpenRaw 1
Connect Position 0 ClosedRaw 0
Connect Zero 0 ClosedRaw 1
Connect failure 0 Healthy 0
Connect OpenRaw 0 OpenSensor 0
Connect Healthy 0 OpenSensor 1
Connect ClosedRaw 0 ClosedSensor 0
Connect Healthy 0 ClosedSensor 1
Connect Position 0 posOut 0
Connect OpenSensor 0 isOpen 0
Connect ClosedSensor 0 isClose 0
Leave-Subsystem

Enter-Subsystem Control
Add-Block PortIn cmdOpen 0 0
Add-Block PortIn isOpen 0 96
Add-Block PortIn isClose 0 192
Add-Block Not NotOpen 144 96
Add-Block Not NotClose 144 192
Add-Block Not NotCommand 144 288
Add-Block And Opening 280 32
Add-Block And Closing 280 208
Add-Block OnDelay OpenTimeout 416 32 @{ tau = '[7]' }
Add-Block OnDelay CloseTimeout 416 208 @{ tau = '[7]' }
Add-Block PortOut OpenAlarm 560 0
Add-Block PortOut OpenRun 560 80
Add-Block PortOut cmdOut 560 160
Add-Block PortOut CloseRun 560 240
Add-Block PortOut CloseAlarm 560 320
Connect isOpen 0 NotOpen 0
Connect isClose 0 NotClose 0
Connect cmdOpen 0 NotCommand 0
Connect cmdOpen 0 Opening 0
Connect NotOpen 0 Opening 1
Connect NotCommand 0 Closing 0
Connect NotClose 0 Closing 1
Connect Opening 0 OpenTimeout 0
Connect Closing 0 CloseTimeout 0
Connect OpenTimeout 0 OpenAlarm 0
Connect Opening 0 OpenRun 0
Connect cmdOpen 0 cmdOut 0
Connect Closing 0 CloseRun 0
Connect CloseTimeout 0 CloseAlarm 0
Leave-Subsystem
Save-Scheme '03-valve-subsystem'

New-Scheme
Add-Block InputContact cmdOpen 0 0 @{ cont_name = 'input:0' }
Add-Block InputContact isOpen 0 96 @{ cont_name = 'input:1' }
Add-Block InputContact isClose 0 192 @{ cont_name = 'input:2' }
Add-Block Not NotOpen 144 96
Add-Block Not NotClose 144 192
Add-Block Not NotCommand 144 288
Add-Block And Opening 280 32
Add-Block And Closing 280 208
Add-Block OnDelay OpenTimeout 416 32 @{ tau = '[7]' }
Add-Block OnDelay CloseTimeout 416 208 @{ tau = '[7]' }
Add-Block OutputContact OpenAlarm 560 0 @{ cont_name = 'out:0' }
Add-Block OutputContact OpenRun 560 80 @{ cont_name = 'out:1' }
Add-Block OutputContact cmdOut 560 160 @{ cont_name = 'out:2' }
Add-Block OutputContact CloseRun 560 240 @{ cont_name = 'out:3' }
Add-Block OutputContact CloseAlarm 560 320 @{ cont_name = 'out:4' }
Connect isOpen 0 NotOpen 0
Connect isClose 0 NotClose 0
Connect cmdOpen 0 NotCommand 0
Connect cmdOpen 0 Opening 0
Connect NotOpen 0 Opening 1
Connect NotCommand 0 Closing 0
Connect NotClose 0 Closing 1
Connect Opening 0 OpenTimeout 0
Connect Closing 0 CloseTimeout 0
Connect OpenTimeout 0 OpenAlarm 0
Connect Opening 0 OpenRun 0
Connect cmdOpen 0 cmdOut 0
Connect Closing 0 CloseRun 0
Connect CloseTimeout 0 CloseAlarm 0
Save-Scheme '04-valve-dll'

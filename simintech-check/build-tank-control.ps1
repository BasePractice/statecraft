param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

foreach ($entry in @{
    Less = 'Логические/Операция МЕНЬШЕ'
    Greater = 'Логические/Операция БОЛЬШЕ'
    RS = 'Триггеры/RS-триггер с приоритетом по сбросу'
}.GetEnumerator()) {
    $file = Join-Path $cache ($entry.Key + '.xprt')
    if (-not (Test-Path $file)) {
        $source = Join-Path (Join-Path $demo $entry.Value) ((Split-Path $entry.Value -Leaf) + '.prt')
        Export-Template $source $file
    }
    $documents[$entry.Key] = [System.Xml.XmlDocument]::new()
    $documents[$entry.Key].Load($file)
}
$classes.Less = 'Операция МЕНЬШЕ'
$classes.Greater = 'Операция БОЛЬШЕ'
$classes.RS = 'RS-триггер с приоритетом по сбросу'

function Add-ValveActuator($prefix, $command, $x, $y) {
    Add-Block Constant ${prefix}Two $x ($y + 64) @{ a = '[2]' }
    Add-Block Product ${prefix}Scale ($x + 144) $y
    Add-Block Constant ${prefix}Minus ($x + 144) ($y + 64) @{ a = '[-1]' }
    Add-Block Sum ${prefix}Direction ($x + 280) $y
    Add-Block LimitedIntegrator ${prefix}Position ($x + 416) $y @{ k = '[0.2]'; Ymin = '[0]'; Ymax = '[1]'; x0 = '[0]' }
    Connect $command 0 ${prefix}Scale 0
    Connect ${prefix}Two 0 ${prefix}Scale 1
    Connect ${prefix}Scale 0 ${prefix}Direction 0
    Connect ${prefix}Minus 0 ${prefix}Direction 1
    Connect ${prefix}Direction 0 ${prefix}Position 0
}

foreach ($mode in @('level','volume')) {
    $target = if ($mode -eq 'level') { '3' } else { '12' }
    $zone = if ($mode -eq 'level') { '0.2' } else { '0.625' }
    New-Scheme
    Add-Block Constant Target 0 0 @{ a = "[$target]" }
    Add-Block Constant Zone 0 64 @{ a = "[$zone]" }
    Add-Block Sum FillThreshold 144 0 @{ a = '[1,-1]' }
    Add-Block Sum DrainThreshold 144 96
    Add-Block Less FillAllowed 416 0
    Add-Block Greater DrainAllowed 416 144
    Add-Block Button FillStart 280 -96
    Add-Block Button DrainStart 280 256
    Add-Block And FillSet 552 -64
    Add-Block And DrainSet 552 224
    Add-Block Not FillReset 552 32
    Add-Block Not DrainReset 552 128
    Add-Block And FillInterlock 688 -96
    Add-Block And DrainInterlock 688 240
    Add-Block Constant Zero 688 64 @{ a = '[0]' }
    Add-Block Equal OutletClosed 832 -240
    Add-Block Equal InletClosed 832 384
    Add-Block RS FillCommand 960 -64
    Add-Block RS DrainCommand 960 208
    Add-ValveActuator Inlet FillCommand 1104 -96
    Add-ValveActuator Outlet DrainCommand 1104 160
    Add-Block Constant Rate 1664 -160 @{ a = '[0.25]' }
    Add-Block Product Inflow 1808 -96
    Add-Block Sum NetFlow 2080 0 @{ a = '[1,-1]' }
    Add-Block LimitedIntegrator Volume 2216 0 @{ k = '[1]'; Ymin = '[0]'; Ymax = '[13]'; x0 = '[4]' }
    Add-Block Piecewise Level 2352 0 @{ t = '[0,4,10,12,13]'; y = '[0,2,4,5,6]' }
    Add-Block Constant MinusHeight 2352 80 @{ a = '[-1]' }
    Add-Block Sum Head 2488 48
    Add-Block Limiter PositiveHead 2624 48 @{ a = '[0]'; b = '[5]' }
    Add-Block Constant Gravity 2624 128 @{ a = '[19.62]' }
    Add-Block Product Energy 2760 64
    Add-Block Sqrt Root 2896 64
    Add-Block Constant Area 2896 144 @{ a = '[0.05]' }
    Add-Block Product Opening 3032 160
    Add-Block Product Outflow 3168 80
    Add-Block Display Plot 3328 -48
    Connect Target 0 FillThreshold 0
    Connect Zone 0 FillThreshold 1
    Connect Target 0 DrainThreshold 0
    Connect Zone 0 DrainThreshold 1
    $measurement = if ($mode -eq 'level') { 'Level' } else { 'Volume' }
    Connect $measurement 0 FillAllowed 0 @(@(2432,-288),@(368,-288),@(368,8))
    Connect $measurement 0 DrainAllowed 0 @(@(2448,-312),@(352,-312),@(352,152))
    Connect FillThreshold 0 FillAllowed 1
    Connect DrainThreshold 0 DrainAllowed 1
    Connect FillStart 0 FillSet 0
    Connect FillAllowed 0 FillSet 1
    Connect DrainStart 0 DrainSet 0
    Connect DrainAllowed 0 DrainSet 1
    Connect FillAllowed 0 FillReset 0
    Connect DrainAllowed 0 DrainReset 0
    Connect FillSet 0 FillInterlock 0
    Connect OutletClosed 0 FillInterlock 1
    Connect DrainSet 0 DrainInterlock 0
    Connect InletClosed 0 DrainInterlock 1
    Connect OutletPosition 0 OutletClosed 0 @(@(1600,-224),@(784,-224))
    Connect Zero 0 OutletClosed 1
    Connect InletPosition 0 InletClosed 0 @(@(1616,400),@(784,400))
    Connect Zero 0 InletClosed 1
    Connect FillInterlock 0 FillCommand 0
    Connect FillReset 0 FillCommand 1
    Connect DrainInterlock 0 DrainCommand 0
    Connect DrainReset 0 DrainCommand 1
    Connect InletPosition 0 Inflow 0
    Connect Rate 0 Inflow 1
    Connect Inflow 0 NetFlow 0
    Connect NetFlow 0 Volume 0
    Connect Volume 0 Level 0
    Connect Level 0 Head 0
    Connect MinusHeight 0 Head 1
    Connect Head 0 PositiveHead 0
    Connect PositiveHead 0 Energy 0
    Connect Gravity 0 Energy 1
    Connect Energy 0 Root 0
    Connect OutletPosition 0 Opening 0
    Connect Area 0 Opening 1
    Connect Root 0 Outflow 0
    Connect Opening 0 Outflow 1
    Connect Outflow 0 NetFlow 1 @(@(3248,88),@(3248,448),@(2032,448),@(2032,8))
    Connect Level 0 Plot 0
    Connect Volume 0 Plot 1
    Save-Scheme '05-tank' "$mode-control"
}

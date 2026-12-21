param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

function Add-Profile($name, $delay, $rise, $fall, $x, $y) {
    Add-Block OnDelay (${name} + 'Delay') $x $y @{ tau = "[$delay]" }
    Add-Block RateLimiter $name ($x + 144) $y @{ x0 = '[0]'; a = "[$rise]"; b = "[-$fall]" }
    Connect Command 0 (${name} + 'Delay') 0
    Connect (${name} + 'Delay') 0 $name 0
}

foreach ($electrode in @('fixed','melting')) {
  foreach ($scenario in @('interactive','test')) {
    New-Scheme
    if ($scenario -eq 'interactive') {
        Add-Block Button Command 0 0
        Set-Property $blocks.Command.Node 'custom_props' 'fixed_button' (Plain 0)
    } else {
        Add-Block Constant TickRate -288 0 @{ a = '[1]' }
        Add-Block Integrator Clock -144 0 @{ k = '[1]'; x0 = '[0]' }
        Add-Block Piecewise Command 0 0 @{
            t = '[0,1,1.001,15,15.001,22,22.001,45,45.001,60]'
            y = '[0,0,1,1,0,0,1,1,0,0]'
        }
        Connect TickRate 0 Clock 0
        Connect Clock 0 Command 0
    }
    Add-Block OffDelay Gas 288 -128 @{ tau = '[4]' }
    Connect Command 0 Gas 0
    Add-Profile Current 3 0.5 0.5 144 0
    Add-Profile Voltage 3 0.5 0.5 144 80
    Add-Profile Travel 5 0.5 0.5 144 160
    if ($electrode -eq 'fixed') {
        Add-Block OnDelay PulseStart 144 240 @{ tau = '[1]' }
        Add-Block OnDelay PulseEnd 144 320 @{ tau = '[2]' }
        Add-Block Not BeforeEnd 288 320
        Add-Block And Oscillator 432 256
        Connect Command 0 PulseStart 0
        Connect Command 0 PulseEnd 0
        Connect PulseEnd 0 BeforeEnd 0
        Connect PulseStart 0 Oscillator 0
        Connect BeforeEnd 0 Oscillator 1
    } else {
        Add-Profile Wire 2 0.5 0.5 144 240
    }
    Add-Block Display GasPlot 640 -128
    Add-Block Display ArcPlot 640 0
    Add-Block Display MotionPlot 640 160
    Connect Gas 0 GasPlot 0
    Connect Command 0 GasPlot 1
    Connect Current 0 ArcPlot 0
    Connect Voltage 0 ArcPlot 1
    Connect Travel 0 MotionPlot 0
    if ($electrode -eq 'fixed') {
        Connect Oscillator 0 MotionPlot 1
    } else {
        Connect Wire 0 MotionPlot 1
    }
    $filename = if ($scenario -eq 'test') { $electrode + '-test' } else { $electrode }
    Save-Scheme '08-timing-diagram' $filename
  }
}

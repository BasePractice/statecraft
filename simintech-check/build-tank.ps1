param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

New-Scheme
Add-Block Button Fill 0 0
Add-Block Constant Rate 0 64 @{ a = '[0.25]' }
Add-Block Product Inflow 144 16
Add-Block Sum NetFlow 280 48 @{ a = '[1,-1]' }
Add-Block LimitedIntegrator Volume 416 48 @{ k = '[1]'; Ymin = '[0]'; Ymax = '[13]'; x0 = '[4]' }
Add-Block Piecewise Level 552 48 @{ t = '[0,4,10,12,13]'; y = '[0,2,4,5,6]' }
Add-Block Constant MinusHeight 552 128 @{ a = '[-1]' }
Add-Block Sum Head 688 80
Add-Block Limiter PositiveHead 824 80 @{ a = '[0]'; b = '[5]' }
Add-Block Constant Gravity 824 160 @{ a = '[19.62]' }
Add-Block Product Energy 960 96
Add-Block Sqrt Root 1096 96
Add-Block Button Drain 960 240
Add-Block Constant OutletArea 960 304 @{ a = '[0.05]' }
Add-Block Product Opening 1096 256
Add-Block Product Outflow 1232 144
Add-Block Display Plot 1392 32
Connect Fill 0 Inflow 0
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
Connect Drain 0 Opening 0
Connect OutletArea 0 Opening 1
Connect Root 0 Outflow 0
Connect Opening 0 Outflow 1
Connect Outflow 0 NetFlow 1 @(@(1280,144),@(1280,384),@(224,384),@(224,56))
Connect Level 0 Plot 0
Connect Volume 0 Plot 1 @(@(480,48),@(480,-64),@(1344,-64),@(1344,24))
Save-Scheme '05-tank'

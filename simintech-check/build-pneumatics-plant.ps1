param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers
$original = [System.Xml.XmlDocument]::new()
$original.Load((Join-Path $PSScriptRoot '09-pneumatics/model.xprt'))
$documents.External = $original

New-Scheme
Add-Block External Controller 0 0
for ($i = 0; $i -lt 2; $i++) {
    $y = 160 * $i
    Add-Block Constant ("Two$i") 112 ($y - 64) @{ a='[2]' }
    Add-Block Product ("Scale$i") 256 $y
    Add-Block Constant ("Minus$i") 256 ($y + 64) @{ a='[-1]' }
    Add-Block Sum ("Direction$i") 400 $y
    Add-Block LimitedIntegrator ("Position$i") 544 $y @{ k='[5]'; Ymin='[0]'; Ymax='[1]'; x0='[0]' }
    Add-Block Constant ("One$i") 544 ($y - 64) @{ a='[1]' }
    Add-Block Constant ("Zero$i") 544 ($y + 64) @{ a='[0]' }
    Add-Block Equal ("Up$i") 688 ($y - 32)
    Add-Block Equal ("Down$i") 688 ($y + 48)
    Add-Block Display ("Plot$i") 832 $y
    Connect Controller $i ("Scale$i") 0
    Connect ("Two$i") 0 ("Scale$i") 1
    Connect ("Scale$i") 0 ("Direction$i") 0
    Connect ("Minus$i") 0 ("Direction$i") 1
    Connect ("Direction$i") 0 ("Position$i") 0
    Connect ("Position$i") 0 ("Up$i") 0
    Connect ("One$i") 0 ("Up$i") 1
    Connect ("Position$i") 0 ("Down$i") 0
    Connect ("Zero$i") 0 ("Down$i") 1
    Connect ("Position$i") 0 ("Plot$i") 0
    Connect Controller $i ("Plot$i") 1
    Connect ("Up$i") 0 Controller (2 * $i) @(@(768,($y - 24)),@(768,(-160 - 32 * $i)),@(-80,(-160 - 32 * $i)),@(-80,(-16 + 32 * $i)))
    Connect ("Down$i") 0 Controller (2 * $i + 1) @(@(784,($y + 56)),@(784,(400 + 32 * $i)),@(-96,(400 + 32 * $i)),@(-96,(0 + 32 * $i)))
}
Save-Scheme '09-pneumatics' 'plant'

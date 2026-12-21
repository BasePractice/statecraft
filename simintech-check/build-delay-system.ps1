param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

$original = [System.Xml.XmlDocument]::new()
$original.Load((Join-Path $PSScriptRoot '07-delay/delay-export.xprt'))
$documents.External = $original
New-Scheme
Add-Block Button Command 0 0
Add-Block External Controller 240 0
Add-Block Display Plot 464 0
Connect Command 0 Controller 0
Connect Command 0 Plot 0
Connect Controller 0 Plot 1
Save-Scheme '07-delay' 'system'

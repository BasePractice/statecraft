param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

$original = [System.Xml.XmlDocument]::new()
$original.Load((Join-Path $PSScriptRoot '09-pneumatics/model.xprt'))
$documents.External = $original
New-Scheme
for ($i = 0; $i -lt 4; $i++) {
    Add-Block Button ('Sensor' + $i) 0 (64 * $i)
}
Add-Block External Controller 240 96
Add-Block Display Cylinders 464 32
Add-Block Display Active 600 160
for ($i = 0; $i -lt 4; $i++) { Connect ('Sensor' + $i) 0 Controller $i }
Connect Controller 0 Cylinders 0
Connect Controller 1 Cylinders 1
Connect Controller 2 Active 0
Connect Controller 2 Active 1
Save-Scheme '09-pneumatics' 'system'

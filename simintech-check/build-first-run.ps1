param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

$template = Join-Path $cache 'AnimationExample.xprt'
if (-not (Test-Path $template)) {
    Export-Template (Join-Path $SimInTechHome 'Demo/Визуализация и анимация/Анимация/Анимация в схемном окне/Анимация в схемном окне.prt') $template
}
$animation = [System.Xml.XmlDocument]::new()
$animation.Load($template)
New-Scheme
Add-Block Constant Rate 0 0 @{ a = '[0.25]' }
Add-Block LimitedIntegrator Position 144 0 @{ k = '[1]'; Ymin = '[0]'; Ymax = '[20]'; x0 = '[0]' }
Add-Block Display Plot 288 0
Connect Rate 0 Position 0
Connect Position 0 Plot 0
Connect Rate 0 Plot 1

function Add-Primitive($sourceName, $name, $x, $y, $color) {
    $source = $animation.SelectNodes('//page/object') | Where-Object { $_.SelectSingleNode('name').InnerText -eq (Plain $sourceName) } | Select-Object -First 1
    $node = $document.ImportNode($source, $true)
    $points = $node.SelectSingleNode('points/value').InnerText
    $anchor = [regex]::Match($points, '\((-?[\d.]+)\s*,\s*(-?[\d.]+)\)')
    $shifted = Shift-Points $points ($x - [double]$anchor.Groups[1].Value) ($y - [double]$anchor.Groups[2].Value)
    Set-Field $node 'points/value' $shifted
    Set-Field $node 'name' (Plain $name)
    Set-Field $node 'color' (Plain $color)
    Set-Property $node 'visual_props' 'Name' (Plain $name)
    Set-Property $node 'visual_props' 'Points' (Plain ([regex]::Match($shifted, '\[.*\]').Value))
    Set-Property $node 'visual_props' 'Color' (Plain $color)
    [void]$page.AppendChild($node)
}
Add-Primitive FillCircle1 Marker 160 144 255
$pageScript = 'if paintstep then begin' + $tick + '#13#10' + $tick + 'move((100*sin(time/3),0),Marker);' + $tick + '#13#10' + $tick + 'end;'
Set-Field $page 'script' (Plain $pageScript)
Save-Scheme '01-simintech' 'first-run'

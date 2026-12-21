param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers

$template = Join-Path $cache 'TankProgram.xprt'
if (-not (Test-Path $template)) {
    $source = Join-Path $demo 'Динамические/Язык программирования/Программа на Си/Программа на Си.prt'
    Export-Template $source $template
}
$documents.Program = [System.Xml.XmlDocument]::new()
$documents.Program.Load($template)

New-Scheme
Add-Block Button Fill 0 0
Add-Block Constant Rate 0 64 @{ a = '[0.25]' }
Add-Block Product Inflow 144 16
Add-Block Sum NetFlow 280 48 @{ a = '[1,-1]' }
Add-Block LimitedIntegrator Volume 416 48 @{ k = '[1]'; Ymin = '[0]'; Ymax = '[13]'; x0 = '[4]' }
Add-Block Program Tank 552 48
$program = $blocks.Tank.Node
$sort = $program.SelectNodes('custom_props/data') | Where-Object { $_.SelectSingleNode('name').InnerText -eq (Plain 'SortType') }
Set-Field $sort 'value/index' (Plain 1)
$code = '%out:0% = (%input:0%_0 <= 4) ? %input:0%_0 / 2 : ((%input:0%_0 <= 10) ? 2 + (%input:0%_0 - 4) / 3 : ((%input:0%_0 <= 12) ? 4 + (%input:0%_0 - 10) / 2 : 5 + %input:0%_0 - 12)); %out:1% = 0.05 * sqrt(19.62 * ((%out:0% > 1) ? %out:0% - 1 : 0));'
$script = @'
initialization
  header = "";
  vars = "";
  code = "@CODE@";
  state = "";
  dbm = "";
  data = "";
end;
input u;
output y, y_1;
if u <= 4 then y = u / 2
else if u <= 10 then y = 2 + (u - 4) / 3
else if u <= 12 then y = 4 + (u - 10) / 2
else y = 5 + u - 12;
if y > 1 then y_1 = 0.05 * sqrt(19.62 * (y - 1))
else y_1 = 0;
'@
$script = $script.Replace('@CODE@', $code)
$encoded = $script.Replace("`r", '').Replace("`n", ($tick + '#13#10' + $tick)).Replace('<', ($tick + '#60' + $tick)).Replace('>', ($tick + '#62' + $tick)).Replace('&', ($tick + '#38' + $tick))
Set-Property $program 'visual_props' 'Script' (Plain $encoded)
Add-Block Button Drain 688 176
Add-Block Product Outflow 824 128
Add-Block Display Plot 984 16
Connect Fill 0 Inflow 0
Connect Rate 0 Inflow 1
Connect Inflow 0 NetFlow 0
Connect NetFlow 0 Volume 0
Connect Volume 0 Tank 0
Connect Tank 1 Outflow 0
Connect Drain 0 Outflow 1
Connect Outflow 0 NetFlow 1 @(@(896,128),@(896,288),@(240,288),@(240,56))
Connect Tank 0 Plot 0
Connect Volume 0 Plot 1 @(@(480,48),@(480,-64),@(936,-64),@(936,24))
Save-Scheme '05-tank' 'program'

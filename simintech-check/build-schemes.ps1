param(
    [string]$SimInTechHome = 'D:\SimInTech64',
    [switch]$ReuseTemplates,
    [ValidateSet('02','06','All','Helpers')][string]$Practice = 'All'
)

$ErrorActionPreference = 'Stop'
$editor = Join-Path $SimInTechHome 'bin/mmain.exe'
$cache = Join-Path ([System.IO.Path]::GetTempPath()) 'statecraft-sit-templates'
$demo = Join-Path $SimInTechHome 'Demo/Генерация кода Си и подключение DLL/Тесты генерации кода Си для блоков'
New-Item -ItemType Directory -Force $cache | Out-Null
$templates = @{
    Constant = 'Источники/Константа'
    Sum = 'Операторы/Сумматор'
    Integrator = 'Динамические/Интегратор'
    LimitedIntegrator = 'Динамические/Интегратор с ограничением'
    Product = 'Операторы/Перемножитель'
    Equal = 'Логические/Операция РАВНО'
    And = 'Логические/Оператор И'
    Not = 'Логические/Оператор НЕ'
    OnDelay = 'Задержки и импульсы/Задержка по включению'
    Piecewise = 'Нелинейные/Ломаная статическая характеристика'
    Limiter = 'Нелинейные/Ограничитель'
    Sqrt = 'Функции/Корень квадратный'
    OffDelay = 'Задержки и импульсы/Задержка по выключению'
}

function Export-Template($source, $destination) {
    if (Test-Path -LiteralPath $destination) { Remove-Item -LiteralPath $destination }
    $process = Start-Process -FilePath $editor -ArgumentList @('/silentmode','/nodialogs','/nomainform',('"' + $source + '"'),'/saveas',('"' + $destination + '"'),'/close','/exit') -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit(30000)) { $process.Kill(); throw "Истекло время экспорта $source" }
    if ($process.ExitCode -ne 0 -or -not (Test-Path $destination)) { throw "Не удалось экспортировать $source" }
}

if (-not $ReuseTemplates) {
    foreach ($entry in $templates.GetEnumerator()) {
        $relative = $entry.Value
        $source = Join-Path (Join-Path $demo $relative) ((Split-Path $relative -Leaf) + '.prt')
        Export-Template $source (Join-Path $cache ($entry.Key + '.xprt'))
    }
    Export-Template (Join-Path $PSScriptRoot '07-delay/Задержка.prt') (Join-Path $cache 'Display.xprt')
    Export-Template (Join-Path $PSScriptRoot '07-delay/Задержка автомат.prt') (Join-Path $cache 'Base.xprt')
}
else {
    foreach ($entry in $templates.GetEnumerator()) {
        $destination = Join-Path $cache ($entry.Key + '.xprt')
        if (-not (Test-Path $destination)) {
            $relative = $entry.Value
            $source = Join-Path (Join-Path $demo $relative) ((Split-Path $relative -Leaf) + '.prt')
            Export-Template $source $destination
        }
    }
}
if (-not (Test-Path (Join-Path $cache 'Subports.xprt'))) {
    Export-Template (Join-Path $SimInTechHome 'Demo/Приёмы работы/Субмодели/Клонирование портов субмоделей.prt') (Join-Path $cache 'Subports.xprt')
}
if (-not (Test-Path (Join-Path $cache 'RateLimiter.xprt'))) {
    Export-Template (Join-Path $demo 'Динамические/RateLimiter/Кодогенерация Rate Limiter (Ограничитель скорости изменения сигнала).prt') (Join-Path $cache 'RateLimiter.xprt')
}

$documents = @{}
foreach ($name in @($templates.Keys) + @('Display','Base','Subports','RateLimiter')) {
    $documents[$name] = [System.Xml.XmlDocument]::new()
    $documents[$name].PreserveWhitespace = $false
    $documents[$name].Load((Join-Path $cache ($name + '.xprt')))
}
$classes = @{
    Constant = 'Константа'; Sum = 'Сумматор'; Integrator = 'Интегратор'
    LimitedIntegrator = 'Интегратор с ограничением'; Product = 'Перемножитель'
    Equal = 'Операция РАВНО'; And = 'Оператор И'; Not = 'Оператор НЕ'
    Display = 'Временной график'; Output = 'Выходной контакт s3'
    Button = 'Кнопка'; OnDelay = 'Задержка по включению'
    Submodel = 'Субмодель'; PortIn = 'Порт входа'; PortOut = 'Порт выхода'
    InputContact = 'Входной контакт'; OutputContact = 'Выходной контакт'
    External = 'Внешняя DLL'
    Program = 'Язык программирования'
    Piecewise = 'Ломаная статическая характеристика'; Limiter = 'Ограничитель'; Sqrt = 'Корень квадратный'
    OffDelay = 'Задержка по выключению'; RateLimiter = 'Ограничитель скорости изменения сигнала'
}
$documents.Output = $documents.Integrator
$documents.Button = $documents.Display
$documents.Submodel = $documents.Subports
$documents.PortIn = $documents.Subports
$documents.PortOut = $documents.Subports
$documents.InputContact = $documents.Base
$documents.OutputContact = $documents.Base
$documents.External = $documents.Display
$documents.Program = $documents.Base
$tick = [string][char]96

function Plain($value) { $tick + $value + $tick }
function Set-Field($node, $field, $value) {
    $target = $node.SelectSingleNode($field)
    if ($null -eq $target) { throw "Нет поля $field" }
    $target.InnerText = $value
}
function Set-Property($node, $section, $name, $value) {
    $data = $node.SelectNodes("$section/data") | Where-Object { $_.SelectSingleNode('name').InnerText -eq (Plain $name) } | Select-Object -First 1
    if ($null -eq $data) { throw "Нет свойства $section/$name" }
    $data.SelectSingleNode('value').InnerText = $value
    if ($section -eq 'custom_props' -and $value.StartsWith([string][char]96 + '[')) {
        $data.SelectSingleNode('textvalue').InnerText = $value
    }
}
function Number($value) { ([double]$value).ToString('0.########', [Globalization.CultureInfo]::InvariantCulture) }
function Shift-Points($text, $deltaX, $deltaY) {
    [regex]::Replace($text, '\((-?[\d.]+)\s*,\s*(-?[\d.]+)\)', {
        param($match)
        '(' + (Number ([double]$match.Groups[1].Value + $deltaX)) + ' , ' + (Number ([double]$match.Groups[2].Value + $deltaY)) + ')'
    })
}
function New-Scheme {
    $script:document = $documents.Integrator.CloneNode($true)
    $script:page = $document.SelectSingleNode('//page')
    foreach ($object in @($page.SelectNodes('object'))) { [void]$page.RemoveChild($object) }
    $script:blocks = @{}
    $script:count = 0
}
function Add-Block($type, $name, $x, $y, $properties = @{}) {
    $template = $documents[$type].SelectNodes('//page/object') | Where-Object { $_.SelectSingleNode('class_name').InnerText -eq (Plain $classes[$type]) } | Select-Object -First 1
    if ($null -eq $template) { throw "Нет шаблона $type" }
    $node = $document.ImportNode($template, $true)
    $pointText = $node.SelectSingleNode('points/value').InnerText
    $anchor = [regex]::Match($pointText, '\((-?[\d.]+)\s*,\s*(-?[\d.]+)\)')
    if (-not $anchor.Success) { throw "Нет координат $type" }
    $oldX = [double]$anchor.Groups[1].Value
    $oldY = [double]$anchor.Groups[2].Value
    $deltaX = $x - $oldX
    $deltaY = $y - $oldY
    $shifted = Shift-Points $pointText $deltaX $deltaY
    Set-Field $node 'points/value' $shifted
    Set-Property $node 'visual_props' 'Points' (Plain ([regex]::Match($shifted, '\[.*\]').Value))
    if ($null -ne $node.SelectSingleNode('blockimage/page/x')) {
        Set-Field $node 'blockimage/page/x' (Plain (Number $x))
        Set-Field $node 'blockimage/page/y' (Plain (Number $y))
    }
    foreach ($port in $node.SelectNodes('ports/port')) {
        if ($type -eq 'And') { Set-Field $port 'inversebyte' (Plain 0) }
        foreach ($axis in @('x_glob','y_glob')) {
            $offset = if ($axis -eq 'x_glob') { $deltaX } else { $deltaY }
            $field = $port.SelectSingleNode($axis)
            $field.InnerText = Plain (Number ([double]$field.InnerText.Trim($tick) + $offset))
        }
    }
    Set-Field $node 'name' (Plain $name)
    $identifier = $count.ToString('x')
    Set-Field $node 'uid' (Plain $identifier)
    Set-Field $node 'indexstr' (Plain $count)
    Set-Property $node 'visual_props' 'Name' (Plain $name)
    Set-Property $node 'visual_props' 'BlockIndex' (Plain $count)
    Set-Property $node 'visual_props' 'UID' (Plain $identifier)
    foreach ($property in $properties.Keys) { Set-Property $node 'custom_props' $property (Plain $properties[$property]) }
    [void]$page.AppendChild($node)
    $blocks[$name] = @{ Node = $node; Index = $count }
    $script:count++
}
function Port($name, $mode, $index) {
    $ports = @($blocks[$name].Node.SelectNodes('ports/port') | Where-Object { $_.SelectSingleNode('mode').InnerText -eq (Plain $mode) })
    $port = $ports[$index]
    if ($null -eq $port) { throw "Нет порта $name $mode $index" }
    @([double]$port.SelectSingleNode('x_glob').InnerText.Trim($tick), [double]$port.SelectSingleNode('y_glob').InnerText.Trim($tick))
}
function Port-Index($name, $mode, $index) {
    $ports = @($blocks[$name].Node.SelectNodes('ports/port'))
    $matching = 0
    for ($position = 0; $position -lt $ports.Count; $position++) {
        if ($ports[$position].SelectSingleNode('mode').InnerText -eq (Plain $mode)) {
            if ($matching -eq $index) { return $position }
            $matching++
        }
    }
    throw "Нет порта $name $mode $index"
}
function Connect($from, $outputIndex, $to, $inputIndex, $route = @()) {
    $template = $documents.Integrator.SelectSingleNode('//page/object[class_name="`Математическая связь`"]')
    $wire = $document.ImportNode($template, $true)
    $wireName = 'Wire' + $page.SelectNodes('object[start_bl_name]').Count
    Set-Field $wire 'name' (Plain $wireName)
    Set-Property $wire 'visual_props' 'Name' (Plain $wireName)
    $start = Port $from 1 $outputIndex
    $end = Port $to 0 $inputIndex
    if ($route.Count -eq 0 -and $start[1] -ne $end[1]) {
        $middle = [Math]::Round((($start[0] + $end[0]) / 2) / 8) * 8
        $route = @(@($middle, $start[1]), @($middle, $end[1]))
    }
    $points = [System.Collections.Generic.List[object]]::new()
    $points.Add($start)
    foreach ($point in $route) { $points.Add($point) }
    $points.Add($end)
    $coordinates = ($points | ForEach-Object { '(' + (Number $_[0]) + ' , ' + (Number $_[1]) + ')' }) -join ','
    foreach ($field in @('start_bl_name','end_bl_name','start_bl_index','end_bl_index','start_port_index','end_port_index','start_x','start_y','end_x','end_y')) {
        $values = @{
            start_bl_name = $from; end_bl_name = $to; start_bl_index = $blocks[$from].Index; end_bl_index = $blocks[$to].Index
            start_port_index = (Port-Index $from 1 $outputIndex); end_port_index = (Port-Index $to 0 $inputIndex); start_x = $start[0]; start_y = $start[1]; end_x = $end[0]; end_y = $end[1]
        }
        Set-Field $wire $field (Plain $values[$field])
    }
    Set-Field $wire 'base_points/value' (Plain ('[' + $coordinates + ']'))
    [void]$page.AppendChild($wire)
}
function Save-Scheme($directory, $basename = 'model') {
    foreach ($wire in @($page.SelectNodes('object') | Where-Object { $_.SelectSingleNode('obj_type').InnerText -eq (Plain 101) })) {
        [void]$page.AppendChild($wire)
    }
    $destination = Join-Path $PSScriptRoot $directory
    New-Item -ItemType Directory -Force $destination | Out-Null
    $export = Join-Path $destination ($basename + '.xprt')
    $project = Join-Path $destination ($basename + '.prt')
    $document.Save($export)
    Export-Template $export $project
}

if ($Practice -eq 'Helpers') { return }

if ($Practice -in @('02','All')) {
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
    Add-Block Not NotCommand 144 336
    Add-Block Not NotOpen 800 -112
    Add-Block Not NotClosed 800 208
    Add-Block And Opening 936 -64
    Add-Block And Closing 936 144
    Add-Block OnDelay OpenTimeout 1072 -64 @{ tau = '[7]' }
    Add-Block OnDelay CloseTimeout 1072 144 @{ tau = '[7]' }
    Add-Block Sum Fault 1208 48
    Add-Block Display PositionPlot 1208 -192
    Add-Block Display StatusPlot 1344 192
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
    Connect Command 0 NotCommand 0
    Connect OpenSensor 0 NotOpen 0
    Connect ClosedSensor 0 NotClosed 0
    Connect Command 0 Opening 0
    Connect NotOpen 0 Opening 1
    Connect NotCommand 0 Closing 0
    Connect NotClosed 0 Closing 1
    Connect Opening 0 OpenTimeout 0
    Connect Closing 0 CloseTimeout 0
    Connect OpenTimeout 0 Fault 0
    Connect CloseTimeout 0 Fault 1
    Connect Position 0 PositionPlot 0
    Connect Command 0 PositionPlot 1
    Connect OpenSensor 0 StatusPlot 0
    Connect Fault 0 StatusPlot 1
    Save-Scheme '02-valve'
}

if ($Practice -notin @('06','All')) { return }
New-Scheme
Add-Block Constant Setpoint 80 160 @{ a = '[1]' }
Add-Block Sum Error 240 160 @{ a = '[1,-1]' }
Add-Block Integrator Regulator 400 160 @{ k = '[1]'; x0 = '[0]' }
Add-Block Output REG_OUTPUT 560 160
Add-Block Display Plot 560 288
Connect Setpoint 0 Error 0
Connect Error 0 Regulator 0
Connect Regulator 0 REG_OUTPUT 0
Connect Regulator 0 Plot 0 @(@(480,160),@(480,272))
Connect Setpoint 0 Plot 1 @(@(128,160),@(128,320),@(512,320),@(512,296))
Connect Regulator 0 Error 1 @(@(448,224),@(192,224),@(192,176))
Save-Scheme '06-br-controller'

New-Scheme
Add-Block InputContact Setpoint 80 160 @{ cont_name = 'input:0'; a = '[1]' }
Add-Block Sum Error 240 160 @{ a = '[1,-1]' }
Add-Block Integrator Regulator 400 160 @{ k = '[1]'; x0 = '[0]' }
Add-Block OutputContact RegOutput 560 160 @{ cont_name = 'out:0' }
foreach ($entry in @(@('Setpoint',0), @('RegOutput',1))) {
    $property = $blocks[$entry[0]].Node.SelectNodes('custom_props/data') | Where-Object { $_.SelectSingleNode('name').InnerText -eq (Plain 'cont_type') }
    Set-Field $property 'value/index' (Plain $entry[1])
}
Connect Setpoint 0 Error 0
Connect Regulator 0 Error 1 @(@(448,224),@(192,224),@(192,176))
Connect Error 0 Regulator 0
Connect Regulator 0 RegOutput 0
Save-Scheme '06-br-controller' 'codegen'

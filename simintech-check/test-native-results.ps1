param([string]$Results = (Join-Path $PSScriptRoot 'results'))

$ErrorActionPreference = 'Stop'
$culture = [System.Globalization.CultureInfo]::InvariantCulture

function Read-Trace([string]$name) {
    $rows = @(Import-Csv -LiteralPath (Join-Path $Results ($name + '.csv')))
    if ($rows.Count -eq 0) { throw "Пустая трасса $name" }
    return $rows
}

function Get-TraceValue($row, [int]$column) {
    return [double]::Parse($row.("Trace" + $column), $culture)
}

function Assert-Trace([bool]$condition, [string]$message) {
    if (-not $condition) { throw $message }
}

function Assert-Near([double]$actual, [double]$expected, [double]$tolerance, [string]$message) {
    Assert-Trace ([Math]::Abs($actual - $expected) -le $tolerance) "$message. Получено $actual, ожидалось $expected"
}

$valve = @(Read-Trace '02')
foreach ($name in '03','04') {
    $other = @(Read-Trace $name)
    Assert-Trace ($other.Count -eq $valve.Count) "Разная длина трасс 02 и $name"
    for ($i = 0; $i -lt $valve.Count; $i++) {
        Assert-Near (Get-TraceValue $other[$i] 0) (Get-TraceValue $valve[$i] 0) 0.025 "Положение клапана $name, строка $i"
    }
}
Assert-Near (Get-TraceValue $valve[6] 0) 1 0.01 'Клапан открыт'
Assert-Near (Get-TraceValue $valve[8] 3) 1 0.01 'Отказ датчика обнаружен'
$normal = @(Read-Trace '02n')
Assert-Near (Get-TraceValue $normal[6] 2) 1 0.01 'Концевик открытия'
Assert-Near (Get-TraceValue $normal[-1] 0) 0 0.01 'Клапан закрылся'

foreach ($name in '05','05v','05d','05z','05w') {
    foreach ($row in (Read-Trace $name)) {
        $inlet = Get-TraceValue $row 2
        $outlet = Get-TraceValue $row 3
        Assert-Trace (-not ($inlet -gt 0.001 -and $outlet -gt 0.001)) "Оба клапана открыты в $name"
    }
}
Assert-Near (Get-TraceValue (@(Read-Trace '05')[-1]) 1) 3.0167 0.03 'Уровень после заполнения'
Assert-Near (Get-TraceValue (@(Read-Trace '05v')[-1]) 0) 12.025 0.04 'Объём после заполнения'
Assert-Near (Get-TraceValue (@(Read-Trace '05d')[-1]) 0) 5.8681 0.04 'Объём после слива'
$narrow = Get-TraceValue (@(Read-Trace '05z')[-1]) 1
$wide = Get-TraceValue (@(Read-Trace '05w')[-1]) 1
Assert-Trace ($narrow -gt $wide) 'Зона нечувствительности не изменила уровень остановки'

$regulator = @(Read-Trace '06')
Assert-Trace ((Get-TraceValue $regulator[-1] 2) -gt 0.99) 'Регулятор не вышел на установившийся режим'
$delay = @(Read-Trace '07')
foreach ($i in 0..4) {
    Assert-Near (Get-TraceValue $delay[$i] 0) ([int]('10110'[$i].ToString())) 0.01 "Вход задержки $i"
    Assert-Near (Get-TraceValue $delay[$i] 1) ([int]('01011'[$i].ToString())) 0.01 "Выход задержки $i"
}
foreach ($name in '08','08m') {
    $rows = @(Read-Trace $name)
    $starts = 0
    $previous = 0
    $peak = 0
    foreach ($row in $rows) {
        $command = Get-TraceValue $row 0
        if ($command -gt 0.5 -and $previous -le 0.5) { $starts++ }
        $previous = $command
        for ($i = 1; $i -le 5; $i++) {
            $value = Get-TraceValue $row $i
            Assert-Trace ($value -ge -0.001 -and $value -le 1.001) "Профиль вне диапазона в $name"
        }
        $peak = [Math]::Max($peak, (Get-TraceValue $row 5))
    }
    Assert-Trace ($starts -eq 2 -and $peak -gt 0.9) "Не найдены два цикла или профиль в $name"
    Assert-Near (Get-TraceValue $rows[-1] 1) 0 0.01 "Газ выключен в $name"
}
$plant = @(Read-Trace '09')
Assert-Trace (@($plant | Where-Object { (Get-TraceValue $_ 3) -gt 0.9 }).Count -gt 0) 'Первый цилиндр не выдвинулся'
Assert-Trace (@($plant | Where-Object { (Get-TraceValue $_ 4) -gt 0.9 }).Count -gt 0) 'Второй цилиндр не выдвинулся'
Assert-Near (Get-TraceValue (@(Read-Trace '09f')[-1]) 2) 0 0.01 'Контроллер остановлен при отказе'

$lift = @(Read-Trace '11')
foreach ($row in $lift) {
    $door = Get-TraceValue $row 1
    $traction = Get-TraceValue $row 2
    $doorMotor = Get-TraceValue $row 3
    Assert-Trace (-not ($door -gt 0.01 -and [Math]::Abs($traction) -gt 0.01)) 'Ход при открытой двери'
    Assert-Trace (-not ([Math]::Abs($traction) -gt 0.01 -and [Math]::Abs($doorMotor) -gt 0.01)) 'Одновременная работа приводов'
    Assert-Trace ((Get-TraceValue $row 5) -le 4) 'Превышена вместимость кабины'
}
Assert-Near (Get-TraceValue $lift[-1] 9) 1 0.01 'Пассажир доставлен'
Assert-Near (Get-TraceValue $lift[-1] 4) 0 0.01 'Очередь пуста'
Assert-Near (Get-TraceValue $lift[-1] 5) 0 0.01 'Кабина пуста'
Write-Output 'Проверки трасс SimInTech пройдены'

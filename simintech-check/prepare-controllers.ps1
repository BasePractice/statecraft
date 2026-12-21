param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
$repository = Split-Path -Parent $PSScriptRoot
$editor = Join-Path $SimInTechHome 'bin/mmain.exe'
$controllers = @(
    @{ Directory = '07-delay'; Export = 'Задержка автомат.xprt'; Name = 'delay_fsm'; Source = 'c_sources/02-fsm-delay' },
    @{ Directory = '09-pneumatics'; Export = 'automate.xprt'; Name = 'pneumo_ctrl'; Source = 'c_sources/08-fsm-control-pneumo' }
)

foreach ($controller in $controllers) {
    $directory = Join-Path $PSScriptRoot $controller.Directory
    $sources = Join-Path $directory 'sources'
    New-Item -ItemType Directory -Force -Path $sources | Out-Null
    foreach ($extension in @('.h', '.c')) {
        Copy-Item -LiteralPath (Join-Path (Join-Path $repository $controller.Source) ($controller.Name + $extension)) -Destination $sources
    }
    Copy-Item -LiteralPath (Join-Path $repository 'c_sources/common/base_types.h') -Destination $sources
    $includePath = [System.Security.SecurityElement]::Escape(($sources -replace '\\', '/'))
    $header = '`#include "' + $includePath + '/' + $controller.Name + '.h"`#13#10`#include "' + $includePath + '/' + $controller.Name + '.c"`#13#10'
    if ($controller.Name -eq 'delay_fsm') {
        $header += '`struct DelayEngine engine = {DEFAULT_DELAY_STATE};`#13#10`enum DelayInputSymbol symbol;`#13#10`enum DelayOutputSymbol output;`'
    } else {
        $header = '`#define PNEUMO_SIMULATE`#13#10' + $header
        $header += '`struct PneumoEngine engine;`'
    }
    $text = [System.IO.File]::ReadAllText((Join-Path $directory $controller.Export))
    $pattern = '(?s)(<name>`header`</name>.*?<value>).*?(</value>)'
    if ([regex]::Matches($text, $pattern).Count -ne 1) { throw 'Не найден единственный заголовок блока' }
    $text = [regex]::Replace($text, $pattern, { param($match) $match.Groups[1].Value + $header + $match.Groups[2].Value })
    $export = Join-Path $directory 'controller.xprt'
    $project = Join-Path $directory 'controller.prt'
    [System.IO.File]::WriteAllText($export, $text, [System.Text.UTF8Encoding]::new($false))
    $process = Start-Process -FilePath $editor -ArgumentList @('/silentmode','/nodialogs','/nomainform', ('"' + $export + '"'), '/saveas', ('"' + $project + '"'), '/close', '/exit') -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit(30000)) { $process.Kill(); throw 'Истекло время сохранения проекта' }
    if ($process.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $project)) { throw 'Редактор не сохранил проект' }
}

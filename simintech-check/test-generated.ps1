$ErrorActionPreference = 'Stop'
$repository = Split-Path -Parent $PSScriptRoot
$output = Join-Path ([System.IO.Path]::GetTempPath()) 'statecraft-test-generated.exe'
$compiler = (Get-Command gcc -ErrorAction Stop).Source
& $compiler -std=c90 -Wall -Wextra -Werror -DPNEUMO_SIMULATE `
    '-I' (Join-Path $repository 'c_sources/common') `
    '-I' (Join-Path $repository 'c_sources/08-fsm-control-pneumo') `
    (Join-Path $PSScriptRoot 'test-generated.c') `
    (Join-Path $repository 'c_sources/08-fsm-control-pneumo/pneumo_ctrl.c') '-o' $output
if ($LASTEXITCODE -ne 0) { throw 'Не удалось собрать проверку' }
Push-Location $PSScriptRoot
try {
    & $output
    if ($LASTEXITCODE -ne 0) { throw 'Проверка контроллеров завершилась с ошибкой' }
    $valve = Join-Path ([System.IO.Path]::GetTempPath()) 'statecraft-test-valve.exe'
    & $compiler -std=c90 -Wall -Wextra -Werror (Join-Path $PSScriptRoot 'test-valve.c') '-o' $valve
    if ($LASTEXITCODE -ne 0) { throw 'Не удалось собрать проверку клапана' }
    & $valve
    if ($LASTEXITCODE -ne 0) { throw 'Проверка клапана завершилась с ошибкой' }
} finally {
    Pop-Location
}

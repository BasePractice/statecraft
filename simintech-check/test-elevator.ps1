$ErrorActionPreference = 'Stop'
$compiler = (Get-Command gcc -ErrorAction Stop).Source
$directory = Join-Path $PSScriptRoot '11-knuth-elevator'
$temporary = Join-Path ([System.IO.Path]::GetTempPath()) 'statecraft-elevator-tests'
New-Item -ItemType Directory -Force $temporary | Out-Null
$test = Join-Path $temporary 'test.exe'
& $compiler -std=c90 -Wall -Wextra -Werror -pedantic (Join-Path $directory 'elevator.c') (Join-Path $directory 'test-elevator.c') '-o' $test
if ($LASTEXITCODE -ne 0) { throw 'Не удалось собрать проверку лифта' }
Push-Location $temporary
try {
    & $test
    if ($LASTEXITCODE -ne 0) { throw 'Сценарии лифта завершились с ошибкой' }
} finally { Pop-Location }
$test = Join-Path $temporary 'test-dll.exe'
& $compiler -std=c90 -Wall -Wextra -Werror (Join-Path $directory 'test-dll.c') '-o' $test
if ($LASTEXITCODE -ne 0) { throw 'Не удалось собрать проверку DLL' }
Push-Location $directory
try {
    & $test
    if ($LASTEXITCODE -ne 0) { throw 'Проверка DLL завершилась с ошибкой' }
} finally { Pop-Location }

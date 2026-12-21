$ErrorActionPreference = 'Stop'
$directory = Join-Path $PSScriptRoot '08-timing-diagram'
$temporary = Join-Path ([System.IO.Path]::GetTempPath()) (([guid]::NewGuid().ToString()) + '.exe')
try {
    & gcc -std=c90 -pedantic -Wall -Wextra -Werror (Join-Path $directory 'timing.c') (Join-Path $directory 'test-timing.c') -o $temporary
    if ($LASTEXITCODE -ne 0) { throw 'Ошибка компиляции модели циклограммы' }
    & $temporary
    if ($LASTEXITCODE -ne 0) { throw 'Ошибка проверки модели циклограммы' }
} finally {
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
}

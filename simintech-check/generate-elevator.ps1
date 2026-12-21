param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
$directory = Join-Path $PSScriptRoot '11-knuth-elevator'
$project = Join-Path $directory 'interface.prt'
$started = [DateTime]::UtcNow
$process = Start-Process -FilePath (Join-Path $SimInTechHome 'bin/mmain.exe') -WorkingDirectory $directory -ArgumentList @('/silentmode','/nodialogs','/nomainform',('"' + $project + '"'),'/gencode','/close','/exit') -WindowStyle Hidden -PassThru
if (-not $process.WaitForExit(30000)) { $process.Kill(); throw 'Истекло время кодогенерации' }
foreach ($suffix in @('.h','.inc','_init.inc','_state.inc','_conturs.inc')) {
    $file = Get-Item -LiteralPath (Join-Path $directory ('integr' + $suffix))
    if ($file.LastWriteTimeUtc -lt $started.AddSeconds(-2)) { throw "Файл не обновлён $($file.FullName)" }
}
$encoding = [System.Text.UTF8Encoding]::new($false)
$header = Join-Path $directory 'integr.h'
$source = (Join-Path $directory 'bridge.c') -replace '\\', '/'
$text = [System.IO.File]::ReadAllText($header) + [Environment]::NewLine + '#include "' + $source + '"' + [Environment]::NewLine + 'static double elevator_values[15];' + [Environment]::NewLine
[System.IO.File]::WriteAllText($header, $text, $encoding)
$code = "ret = 0;`nif (action == 3) elevator_bridge(input_0, (unsigned int)input_1, elevator_values);`nif (action == 2 || action == 3) {`n"
for ($i = 0; $i -lt 15; $i++) { $code += "    out_$i = elevator_values[$i];`n" }
$code += "}`n"
[System.IO.File]::WriteAllText((Join-Path $directory 'integr.inc'), $code, $encoding)
[System.IO.File]::WriteAllText((Join-Path $directory 'integr_init.inc'), "ret = 0;`nelevator_bridge_init();`nelevator_bridge_read(elevator_values);`n", $encoding)
if ($process.ExitCode -ne 0) { Write-Warning 'Штатная сборка завершилась с ошибкой. Выполните build-generated.ps1.' }

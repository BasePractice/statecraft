param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
$directory = Join-Path $PSScriptRoot '04-valve-dll'
$project = Join-Path $directory 'model.prt'
$started = [DateTime]::UtcNow
$process = Start-Process -FilePath (Join-Path $SimInTechHome 'bin/mmain.exe') -WorkingDirectory $directory -ArgumentList @('/silentmode','/nodialogs','/nomainform',('"' + $project + '"'),'/gencode','/close','/exit') -WindowStyle Hidden -PassThru
if (-not $process.WaitForExit(30000)) { $process.Kill(); throw 'Истекло время кодогенерации' }
foreach ($suffix in @('.h','.inc','_init.inc','_state.inc','_conturs.inc')) {
    $file = Get-Item -LiteralPath (Join-Path $directory ('integr' + $suffix))
    if ($file.LastWriteTimeUtc -lt $started.AddSeconds(-2)) { throw "Файл не обновлён $($file.FullName)" }
}
if ($process.ExitCode -ne 0) {
    Write-Warning 'Штатная сборка завершилась с ошибкой. Проверьте integr.log и выполните build-generated.ps1.'
}

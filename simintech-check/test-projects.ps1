param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
$editor = Join-Path $SimInTechHome 'bin/mmain.exe'
$projects = Get-ChildItem -LiteralPath $PSScriptRoot -Directory |
    Where-Object Name -Match '^\d\d-' |
    ForEach-Object { Get-ChildItem -LiteralPath $_.FullName -File -Filter '*.prt' }
$failed = @()
foreach ($project in $projects) {
    $process = Start-Process -FilePath $editor -WorkingDirectory $project.DirectoryName -ArgumentList @('/silentmode','/nodialogs','/nomainform',('"' + $project.FullName + '"'),'/runstep','/close','/exit') -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit(30000)) {
        $process.Kill()
        $failed += $project.FullName
        Write-Output "Тайм-аут $($project.FullName)"
    } elseif ($process.ExitCode -ne 0) {
        $failed += $project.FullName
        Write-Output "Ошибка $($project.FullName) код $($process.ExitCode)"
    } else {
        Write-Output "Шаг выполнен $($project.FullName)"
    }
}
if ($failed.Count -gt 0) { throw "Не прошли запуск $($failed.Count) проектов" }

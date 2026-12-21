param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
$editor = Join-Path $SimInTechHome 'bin/mmain.exe'
$controllers = @(
    @{ Directory = '07-delay'; Name = 'DelayAutomate' },
    @{ Directory = '09-pneumatics'; Name = 'PneumoAutomate' }
)

foreach ($controller in $controllers) {
    $directory = Join-Path $PSScriptRoot $controller.Directory
    $project = Join-Path $directory 'controller.prt'
    $started = [DateTime]::UtcNow
    $process = Start-Process -FilePath $editor -WorkingDirectory $directory -ArgumentList @('/silentmode','/nodialogs','/nomainform',('"' + $project + '"'),'/gencode','/close','/exit') -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit(30000)) { $process.Kill(); throw 'Истекло время кодогенерации' }
    foreach ($suffix in @('.h', '.inc', '_init.inc', '_state.inc', '_conturs.inc')) {
        $file = Get-Item -LiteralPath (Join-Path $directory ($controller.Name + $suffix))
        if ($file.LastWriteTimeUtc -lt $started.AddSeconds(-2)) { throw "Файл не обновлён $($file.FullName)" }
    }
    if ($process.ExitCode -ne 0) {
        Write-Warning "Кодогенератор вернул $($process.ExitCode). Проверьте журнал и соберите DLL скриптом build-generated.ps1."
    }
    if ($controller.Name -eq 'DelayAutomate') {
        $encoding = [System.Text.UTF8Encoding]::new($false)
        $header = Join-Path $directory 'DelayAutomate.h'
        [System.IO.File]::AppendAllText($header, "`nstatic int delay_tick;`nstatic enum DelayOutputSymbol delay_value;`n", $encoding)
        $init = Join-Path $directory 'DelayAutomate_init.inc'
        [System.IO.File]::AppendAllText($init, "`ndelay_tick = -1;`ndelay_value = DELAY_OUTPUT_ZERO;`n", $encoding)
        $code = @'
ret = 0;
if (action == 3) {
    int tick = (int)(modeltime + 0.0000001);
    if (tick < delay_tick) {
        delay_init(&engine);
        delay_tick = -1;
        delay_value = DELAY_OUTPUT_ZERO;
    }
    if (tick != delay_tick) {
        symbol = (enum DelayInputSymbol)input_0;
        delay_value = delay_engine(&engine, symbol);
        delay_tick = tick;
    }
}
if (action == 2 || action == 3) out_0 = delay_value;
'@
        [System.IO.File]::WriteAllText((Join-Path $directory 'DelayAutomate.inc'), $code, $encoding)
    }
    if ($controller.Name -eq 'PneumoAutomate') {
        $encoding = [System.Text.UTF8Encoding]::new($false)
        [System.IO.File]::AppendAllText((Join-Path $directory 'PneumoAutomate.h'), "`nstatic int pneumo_tick;`nstatic g_boolean_type pneumo_active;`n", $encoding)
        [System.IO.File]::AppendAllText((Join-Path $directory 'PneumoAutomate_init.inc'), "`npneumo_tick = -1;`npneumo_active = 1;`n", $encoding)
        $code = @'
ret = 0;
if (action == 3) {
    int tick = (int)(modeltime * 10.0 + 0.00001);
    if (tick < pneumo_tick) {
        pneumo_engine_init(&engine);
        pneumo_tick = -1;
        pneumo_active = 1;
    }
    if (tick != pneumo_tick) {
        engine.cylinders[0].input_signal[0] = input_0 != 0;
        engine.cylinders[0].input_signal[1] = input_1 != 0;
        engine.cylinders[1].input_signal[0] = input_2 != 0;
        engine.cylinders[1].input_signal[1] = input_3 != 0;
        pneumo_active = pneumo_engine_tick(&engine);
        pneumo_tick = tick;
    }
}
if (action == 2 || action == 3) {
    out_0 = (g_boolean_type)(engine.cylinders[0].output_signal != 0);
    out_1 = (g_boolean_type)(engine.cylinders[1].output_signal != 0);
    out_2 = pneumo_active;
}
'@
        [System.IO.File]::WriteAllText((Join-Path $directory 'PneumoAutomate.inc'), $code, $encoding)
    }
}

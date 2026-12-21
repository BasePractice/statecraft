param(
    [string]$SimInTechHome = 'D:\SimInTech64',
    [ValidateSet('02','02n','03','04','05','05v','05d','05z','05w','06','07','08','08m','09','09f','11','All')][string]$Case = 'All',
    [switch]$KeepFixtures
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'build-schemes.ps1') -SimInTechHome $SimInTechHome -ReuseTemplates -Practice Helpers
. (Join-Path $PSScriptRoot 'add-native-test-templates.ps1')

$cases = @(
    @{ Id='02'; Path='02-valve/model'; Seconds=15; Signals=@(@('Position',0),@('Command',0),@('OpenSensor',0),@('Fault',0)); Buttons=@{Command=@(1,12); SensorFailure=@(3,12)} },
    @{ Id='02n'; Path='02-valve/model'; Seconds=15; Signals=@(@('Position',0),@('Command',0),@('OpenSensor',0),@('Fault',0)); Buttons=@{Command=@(1,8)} },
    @{ Id='03'; Path='03-valve-subsystem/model'; Seconds=15; Signals=@(@('Valve',0),@('Command',0),@('Valve',1),@('Control',0)); Buttons=@{Command=@(1,12); SensorFailure=@(3,12)} },
    @{ Id='04'; Path='04-valve-dll/system'; Seconds=15; Signals=@(@('Position',0),@('Command',0),@('OpenSensor',0),@('Controller',0)); Buttons=@{Command=@(1,12); SensorFailure=@(3,12)} },
    @{ Id='05'; Path='05-tank/level-control'; Seconds=25; Signals=@(@('Volume',0),@('Level',0),@('InletPosition',0),@('OutletPosition',0)); Buttons=@{FillStart=@(1,2)} },
    @{ Id='05v'; Path='05-tank/volume-control'; Seconds=55; Signals=@(@('Volume',0),@('Level',0),@('InletPosition',0),@('OutletPosition',0)); Buttons=@{FillStart=@(1,2)} },
    @{ Id='05d'; Path='05-tank/volume-control'; Seconds=35; Signals=@(@('Volume',0),@('Level',0),@('InletPosition',0),@('OutletPosition',0)); Buttons=@{DrainStart=@(1,2)}; Overrides=@{Target=@{a='[6]'}; Volume=@{x0='[10]'}} },
    @{ Id='05z'; Path='05-tank/level-control'; Seconds=55; Signals=@(@('Volume',0),@('Level',0),@('InletPosition',0),@('OutletPosition',0)); Buttons=@{FillStart=@(1,2)}; Overrides=@{Target=@{a='[5]'}; Zone=@{a='[0]'}} },
    @{ Id='05w'; Path='05-tank/level-control'; Seconds=55; Signals=@(@('Volume',0),@('Level',0),@('InletPosition',0),@('OutletPosition',0)); Buttons=@{FillStart=@(1,2)}; Overrides=@{Target=@{a='[5]'}; Zone=@{a='[0.4]'}} },
    @{ Id='06'; Path='06-br-controller/model'; Seconds=8; Signals=@(@('Setpoint',0),@('Error',0),@('Regulator',0)); Buttons=@{} },
    @{ Id='07'; Path='07-delay/system'; Seconds=7; Signals=@(@('Command',0),@('Controller',0)); Buttons=@{Command=@(@(1,2),@(3,5))} },
    @{ Id='08'; Path='08-timing-diagram/fixed-test'; Seconds=55; Signals=@(@('Command',0),@('Gas',0),@('Current',0),@('Voltage',0),@('Travel',0),@('Oscillator',0)); Buttons=@{} },
    @{ Id='08m'; Path='08-timing-diagram/melting-test'; Seconds=55; Signals=@(@('Command',0),@('Gas',0),@('Current',0),@('Voltage',0),@('Travel',0),@('Wire',0)); Buttons=@{} },
    @{ Id='09'; Path='09-pneumatics/plant'; Seconds=20; Signals=@(@('Controller',0),@('Controller',1),@('Controller',2),@('Position0',0),@('Position1',0)); Buttons=@{} },
    @{ Id='09f'; Path='09-pneumatics/system'; Seconds=4; Signals=@(@('Controller',0),@('Controller',1),@('Controller',2)); Buttons=@{} },
    @{ Id='11'; Path='11-knuth-elevator/system'; Seconds=75; Signals=@(@('Elevator',0),@('Elevator',1),@('Elevator',2),@('Elevator',3),@('Elevator',11),@('Elevator',12),@('Mask9',0),@('Button4',0),@('Button5',0),@('Elevator',13),@('Elevator',14)); Buttons=@{Button4=@(1,2); Button5=@(20,21)} }
)
$results = Join-Path $PSScriptRoot 'results'
New-Item -ItemType Directory -Force $results | Out-Null

function Set-ExistingSource($button, $replacement) {
    $wires = @($page.SelectNodes('object[start_bl_name]') | Where-Object { $_.SelectSingleNode('start_bl_name').InnerText -eq (Plain $button) })
    foreach ($wire in $wires) {
        $destination = $wire.SelectSingleNode('end_bl_name').InnerText.Trim($tick)
        $absolute = [int]$wire.SelectSingleNode('end_port_index').InnerText.Trim($tick)
        $ports = @($blocks[$destination].Node.SelectNodes('ports/port'))
        $input = 0
        for ($j = 0; $j -lt $absolute; $j++) {
            if ($ports[$j].SelectSingleNode('mode').InnerText -eq (Plain 0)) { $input++ }
        }
        [void]$page.RemoveChild($wire)
        Connect $replacement 0 $destination $input
    }
}

foreach ($entry in $cases) {
    if ($Case -ne 'All' -and $Case -ne $entry.Id) { continue }
    $source = Join-Path $PSScriptRoot ($entry.Path + '.xprt')
    $directory = Split-Path $source
    $target = Join-Path $directory 'native-test.xprt'
    $nativeProject = Join-Path $directory 'native-test.prt'
    $driver = Join-Path $directory 'native-driver.xprt'
    $output = Join-Path $results ($entry.Id + '.csv')
    try {
        $script:document = [System.Xml.XmlDocument]::new()
        $document.Load($source)
        $script:page = $document.SelectSingleNode('/Header/project/page')
        $script:blocks = @{}
        $script:count = 0
        foreach ($node in $page.SelectNodes('object[ports/port]')) {
            $name = $node.SelectSingleNode('name').InnerText.Trim($tick)
            $index = [int]$node.SelectSingleNode('indexstr').InnerText.Trim($tick)
            $blocks[$name] = @{ Node=$node; Index=$index }
            $script:count = [Math]::Max($count, $index + 1)
        }
        Set-Field $document.SelectSingleNode('/Header/project') 'isrealtime' (Plain 0)
        if ($entry.ContainsKey('Overrides')) {
            foreach ($blockName in $entry.Overrides.Keys) {
                foreach ($property in $entry.Overrides[$blockName].Keys) {
                    Set-Property $blocks[$blockName].Node 'custom_props' $property (Plain $entry.Overrides[$blockName][$property])
                }
            }
        }
        $signalList = $page.SelectSingleNode('signal_list')
        foreach ($node in @($signalList.SelectNodes('data'))) { [void]$signalList.RemoveChild($node) }
        if ($entry.Buttons.Count -gt 0) {
            Add-Block Constant TestRate -800 -400 @{ a='[1]' }
            Add-Block LimitedIntegrator TestClock -656 -400 @{ k='[1]'; Ymin='[0]'; Ymax='[1000]'; x0='[0]' }
            Add-Block Constant TestOne -656 -320 @{ a='[1]' }
            Connect TestRate 0 TestClock 0
            foreach ($button in $entry.Buttons.Keys) {
                $times = $entry.Buttons[$button]
                if ($times[0] -is [array]) { $intervals = $times } else { $intervals = ,$times }
                $knots = @(0)
                $values = @(0)
                foreach ($interval in $intervals) {
                    $start = $interval[0]; $stop = $interval[1]
                    if ($entry.Id -eq '07') { $start -= 0.01; $stop -= 0.01 }
                    $knots += @($start, ($start + 0.001), $stop, ($stop + 0.001))
                    $values += @(0,1,1,0)
                }
                $knots += 1000
                $values += 0
                $replacement = 'Test' + $button
                $wave = 'Wave' + $button
                $y = -400 + 96 * [array]::IndexOf(@($entry.Buttons.Keys), $button)
                Add-Block Piecewise $wave -480 $y @{
                    t = '[' + (($knots | ForEach-Object { Number $_ }) -join ',') + ']'
                    y = '[' + ($values -join ',') + ']'
                }
                Add-Block Equal $replacement -320 $y
                Connect TestClock 0 $wave 0
                Connect $wave 0 $replacement 0
                Connect TestOne 0 $replacement 1
                Set-ExistingSource $button $replacement
            }
        }
        for ($i = 0; $i -lt $entry.Signals.Count; $i++) {
            $signal = $document.ImportNode($signalExample.SelectSingleNode('//page/signal_list/data'), $true)
            $name = "Trace$i"
            Set-Field $signal 'name' (Plain $name)
            Set-Field $signal 'caption' (Plain $name)
            Set-Field $signal 'value' (Plain 0)
            Set-Field $signal 'textvalue' (Plain 0)
            [void]$signalList.AppendChild($signal)
            Add-Block Writer ('Write' + $name) 4000 (64 * $i)
            Set-Property $blocks[('Write' + $name)].Node 'custom_props' 'signals' (Plain $name)
            $sourceName = $entry.Signals[$i][0]
            if ($entry.Buttons.ContainsKey($sourceName)) { $sourceName = 'Test' + $sourceName }
            Connect $sourceName $entry.Signals[$i][1] ('Write' + $name) 0
        }
        $wireIndex = 0
        foreach ($wire in $page.SelectNodes('object[start_bl_name]')) {
            $wireName = 'NativeWire' + $wireIndex
            Set-Field $wire 'name' (Plain $wireName)
            Set-Property $wire 'visual_props' 'Name' (Plain $wireName)
            $wireIndex++
        }
        foreach ($wire in @($page.SelectNodes('object[start_bl_name]'))) { [void]$page.AppendChild($wire) }
        $document.Save($target)
        Export-Template $target $nativeProject
        $targetPath = $nativeProject -replace '\\','/'
        $outputPath = $output -replace '\\','/'
        if (Test-Path $output) { Remove-Item -LiteralPath $output }
        $scriptText = 'initialization prjid=openproject("' + $targetPath + '",0); initproject(prjid,1); listid=createstringlist;'
        $scriptText += ' settextstringlist(listid,"time'
        for ($i = 0; $i -lt $entry.Signals.Count; $i++) { $scriptText += ",Trace$i" }
        $scriptText += '");'
        for ($i = 0; $i -lt $entry.Signals.Count; $i++) {
            $scriptText += " p$i=getprojectdataptr(prjid,`"Trace$i`");"
        }
        $scriptText += " for (t=1,$($entry.Seconds)) begin runprojectto(prjid,t); waitprojectfortime(prjid,0); rowtext=datatostr(t);"
        for ($i = 0; $i -lt $entry.Signals.Count; $i++) { $scriptText += " rowtext=rowtext+`",`"+datatostr(~(p$i));" }
        $scriptText += ' addstringlist(listid,rowtext,0); end; savestringlisttofile(listid,"' + $outputPath + '"); freeobject(listid); end; finalization closeproject(prjid,0); end;'
        $driverDocument = [System.Xml.XmlDocument]::new()
        $driverDocument.Load((Join-Path $PSScriptRoot '01-simintech/first-run.xprt'))
        $encoded = $scriptText.Replace('<', ($tick + '#60' + $tick)).Replace('>', ($tick + '#62' + $tick))
        Set-Field $driverDocument.SelectSingleNode('/Header/project/page') 'script' (Plain $encoded)
        $driverDocument.Save($driver)
        $process = Start-Process -FilePath $editor -WorkingDirectory $directory -ArgumentList @('/silentmode','/nodialogs','/nomainform',('"' + $driver + '"'),'/runstep','/close','/exit') -WindowStyle Hidden -PassThru
        if (-not $process.WaitForExit(120000)) { $process.Kill(); throw "Истекло время проверки $($entry.Id)" }
        if ($process.ExitCode -ne 0 -or -not (Test-Path $output)) { throw "Ошибка расчёта $($entry.Id), код $($process.ExitCode)" }
        Write-Output "Проверка $($entry.Id) сохранена в $output"
    } finally {
        if (-not $KeepFixtures) {
            foreach ($file in @($target, $nativeProject, $driver, (Join-Path $directory 'native-test.mgr'))) {
                if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
            }
        }
    }
}

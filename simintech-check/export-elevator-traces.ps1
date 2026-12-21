$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'test-elevator.ps1')
$temporary = Join-Path ([System.IO.Path]::GetTempPath()) 'statecraft-elevator-tests'
$scenarios = [ordered]@{}
for ($scenario = 1; $scenario -le 5; $scenario++) {
    $rows = Import-Csv (Join-Path $temporary ("scenario-$scenario.csv"))
    $samples = [System.Collections.Generic.List[object]]::new()
    foreach ($row in $rows) {
        if ([int]$row.tick -gt 1500) { break }
        if ([int]$row.tick % 2 -ne 0) { continue }
        $values = foreach ($name in @('tick','phase','cabin','door','traction','door_motor','k0','k1','k2','k3','k4','kd0','kd1','waiting','riding','delivered','walked')) {
            [int]$row.$name
        }
        $samples.Add([int[]]$values)
    }
    $scenarios["$scenario"] = $samples
}
$json = ConvertTo-Json -InputObject $scenarios -Depth 5 -Compress
$destination = Join-Path $PSScriptRoot '11-knuth-elevator/traces.js'
[System.IO.File]::WriteAllText($destination, 'const traces = ' + $json + ';', [System.Text.UTF8Encoding]::new($false))

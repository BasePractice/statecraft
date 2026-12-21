param([string]$SimInTechHome = 'D:\SimInTech64')

$ErrorActionPreference = 'Stop'
$template = Join-Path $SimInTechHome 'bin/CodeTemplates/MinGW_DLL/src'
$compiler = (Get-Command gcc -ErrorAction Stop).Source
$controllers = @(
    @{ Directory = '04-valve-dll'; Name = 'integr' },
    @{ Directory = '07-delay'; Name = 'DelayAutomate' },
    @{ Directory = '09-pneumatics'; Name = 'PneumoAutomate' }
    @{ Directory = '11-knuth-elevator'; Name = 'integr' }
)

foreach ($controller in $controllers) {
    $directory = Join-Path $PSScriptRoot $controller.Directory
    $temporary = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Path $temporary | Out-Null
    Copy-Item -Path (Join-Path $template '*') -Destination $temporary -Recurse
    $aliases = @{ '.h' = 'prog.h'; '.inc' = 'prog.inc'; '_init.inc' = 'init.inc'; '_state.inc' = 'state.inc'; '_conturs.inc' = 'conturs.inc' }
    foreach ($suffix in $aliases.Keys) {
        Copy-Item -LiteralPath (Join-Path $directory ($controller.Name + $suffix)) -Destination (Join-Path $temporary $aliases[$suffix])
    }
    $output = Join-Path $directory ($controller.Name + '.dll')
    & $compiler -shared -o $output -m64 -s (Join-Path $temporary 'example.c') (Join-Path $temporary 'example.def') '-Wl,--add-stdcall-alias' -fpic -fpack-struct=1 -Wconversion
    if ($LASTEXITCODE -ne 0) { throw "Ошибка компиляции $($controller.Name)" }
}

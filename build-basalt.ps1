$ErrorActionPreference = 'Stop'
$vcvars = 'C:\AI\tools\VS2022\VC\Auxiliary\Build\vcvars64.bat'
if (-not (Test-Path $vcvars)) { throw "VS Build Tools not found at $vcvars" }

$cudaRoot = 'C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v13.5'
if (Test-Path "$cudaRoot\bin\nvcc.exe") {
    $env:CUDA_PATH = $cudaRoot
    $env:PATH = "$cudaRoot\bin;$env:PATH"
}

# Import the MSVC environment into this PowerShell process.
cmd /c "`"$vcvars`" >nul && set" | ForEach-Object {
    $i = $_.IndexOf('=')
    if ($i -gt 0) {
        $name = $_.Substring(0, $i)
        $value = $_.Substring($i + 1)
        Set-Item -Path "Env:$name" -Value $value -ErrorAction SilentlyContinue
    }
}

$cmakeBin = 'C:\AI\tools\cmake\cmake-4.5.1-windows-x86_64\bin'
$ninjaBin = 'C:\AI\tools\ninja'
$env:PATH = "$cmakeBin;$ninjaBin;$env:PATH"

Set-Location C:\AI\Basalt-Ada
Write-Output "=== configure ==="
& cmake -S . -B build-ada -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_CUDA_ARCHITECTURES=89 "-DBASALT_MODELS=qwen4exp"
if ($LASTEXITCODE -ne 0) { "CONFIGURE_FAILED $LASTEXITCODE" | Set-Content C:\AI\build-result.txt; exit $LASTEXITCODE }

Write-Output "=== build ==="
& cmake --build build-ada -j 8
$code = $LASTEXITCODE
"BUILD_EXIT $code" | Set-Content C:\AI\build-result.txt
exit $code

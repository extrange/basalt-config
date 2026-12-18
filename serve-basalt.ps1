$ErrorActionPreference = 'Stop'
if (Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue) {
    exit 0
}
$cudaRoot = 'C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v13.5'
if (Test-Path "$cudaRoot\bin\x64") { $env:PATH = "$cudaRoot\bin\x64;$env:PATH" }
if (Test-Path "$cudaRoot\bin") { $env:PATH = "$cudaRoot\bin;$env:PATH" }
$env:CUDA_PATH = $cudaRoot
Set-Location C:\AI\Basalt-Ada
& .\bin\basalt.exe serve --config C:\AI\models\basalt_config-iq4xs-bf16ple-nvfp4-512k-t10.json *> C:\AI\basalt-iq4xs-bf16ple-t10.server.log
exit $LASTEXITCODE

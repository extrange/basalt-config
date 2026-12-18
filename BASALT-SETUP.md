# Basalt-Ada serving setup

Updated 2026-12-18.

- Engine: `C:\AI\Basalt-Ada` — KurrynDev13/Basalt-Ada git checkout `v0.8.0-ada.1`, `qwen4exp` / `sm_89`, build dir `build-ada`, `.venv`
- Model pack: `C:\AI\models\Qwen4-35B-A3B-UD-IQ4_XS-bf16ple.basalt` (UD-IQ4_XS + BF16 engram table)
- Config: `C:\AI\models\basalt_config-iq4xs-bf16ple-nvfp4-512k-t10.json` (live copy, untracked; public template: `basalt_config-iq4xs-bf16ple-nvfp4-512k-t10.json.example`)
  (`max-context 524288`, `kv nvfp4`, `max-running 2`, `spec 8`, `vision dynamic`, RAM cache 4096 MiB, disk cache 32768 MiB; Qwen thinking sampling: `temperature 1.0`, `top-p 0.95`, `top-k 20`, `min-p 0.0`, `presence-penalty 0.0`, `repetition-penalty 1.0`, `reasoning-effort xhigh`, `reasoning-budget-tokens 262144`, `answer-room auto`)
  - 2 batch slots granted; elastic KV ceiling 1,048,576 tokens total (2 x 524,288)
- Profile: `C:\AI\models\Qwen4-35B-A3B-UD-IQ4_XS-bf16ple.prof`
- Model ID: `local` (config alias; pack manifest name `Qwen4-35B-A3B UD-IQ4_XS BF16ple` also reachable by pack filename)
- API: `http://127.0.0.1:8080/v1` (local) or `http://<tailscale-ip>:8080/v1` (Tailscale)
- Conversation cache: `C:\Users\user\.cache\basalt\<hash>`
- Log: `C:\AI\basalt-iq4xs-bf16ple-t10.server.log`

## Start / stop

- **Start:** desktop **Basalt Start** -> `powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\AI\serve-basalt.ps1`
  - `serve-basalt.ps1` sets the CUDA 13.5 PATH/CUDA_PATH, starts `bin\basalt.exe serve` from `C:\AI\Basalt-Ada`, redirects the log, and exits if port 8080 is already listening.
- **Stop:** desktop **Basalt Stop** -> `powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\AI\stop-basalt.ps1`
  - Sends `POST /v1/unload` so conversations are flushed to disk, then stops the launcher/Python server/engine process tree.
- **At login:** Startup-folder shortcut `C:\Users\user\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup\Basalt.lnk` runs the same hidden `serve-basalt.ps1`.
- **No scheduled tasks** are used; no start-before-login.

## Updating with git

```powershell
cd C:\AI\Basalt-Ada
git pull --ff-only
powershell -NoProfile -ExecutionPolicy Bypass -File C:\AI\build-basalt.ps1
# then stop and start via the desktop shortcuts (or the scripts above)
```

Build toolchain: `C:\AI\tools` (VS2022, CMake, Ninja), CUDA 13.5.

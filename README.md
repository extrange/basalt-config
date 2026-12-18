# Basalt-Ada serving setup (Zephyr)

Local configuration for serving **Qwen4-35B-A3B UD-IQ4_XS (BF16 engram table)**
with [Basalt-Ada](https://github.com/KurrynDev13/Basalt-Ada) on an
RTX 4070 Ti SUPER (16 GB, Ada / sm_89). This repo versions only the small
settings files (config + start/stop/build scripts + setup notes). The engine
checkout (`Basalt-Ada/`), the toolchain (`tools/`), and the 64 GB model pack
are deliberately not tracked; see `.gitignore`. Day-to-day details live in
[BASALT-SETUP.md](BASALT-SETUP.md).

## Quick start

1. Engine: check out Basalt-Ada at tag `v0.8.0-ada.1` (`qwen4exp` / `sm_89`)
   into `Basalt-Ada/` next to this repo's root.
2. Pack: place `Qwen4-35B-A3B-UD-IQ4_XS-bf16ple.basalt` (~64 GB, UD-IQ4_XS
   experts + BF16 `per_layer_token_embd`) in `models/`. Not in git.
3. Build: `.\build-basalt.ps1` (needs CUDA 13.5 and the VS2022/CMake/Ninja
   toolchain in `tools/`).
4. Start: `.\serve-basalt.ps1` (or the desktop **Basalt Start** shortcut;
   a Startup-folder shortcut runs the same script at login).
5. API: `http://127.0.0.1:8080/v1` (localhost or the Tailscale address in the
   config). Model name: **`local`** (config alias). The pack file name also
   works as a request model name.

## Current configuration

`models/basalt_config-iq4xs-bf16ple-nvfp4-512k-t10.json` (live copy, untracked; `.json.example` is the public template):

| Setting | Value |
|---|---|
| Context | 524,288 tokens per slot, `fit-max-tokens` on |
| KV cache | `nvfp4` (7.0 KB/token vs int8's 11.8 KB) |
| Concurrency | `max-running 2` (elastic pool ceiling 1,048,576 tokens) |
| Drafting | DFlash2, `spec 8` |
| Vision | `dynamic` |
| Reasoning | `xhigh` default; thinking budget 262,144 tokens, `answer-room auto` |
| Sampling (Qwen thinking preset) | temp 1.0, top-p 0.95, top-k 20, min-p 0, presence-penalty 0, repetition-penalty 1.0 |
| Experts | 12 GiB resident (VRAM cache + page-locked RAM), RAM reserve 2048 MiB |
| Caches | conversation RAM 4096 MiB, disk 32768 MiB |

Requests that omit sampling/reasoning fields get these defaults; per-request
fields win. This is a thinking-only setup (the non-thinking preset is not
applied).

## Operations

- **Stop:** `.\stop-basalt.ps1` (graceful `/v1/unload`, then process tree).
- **Logs:** `basalt-iq4xs-bf16ple-t10.server.log` beside this README; engine
  log under `%USERPROFILE%\.cache\basalt\<hash>\engine.log`.
- **Generated state (not versioned):** expert profile
  `models\Qwen4-35B-A3B-UD-IQ4_XS-bf16ple.prof` (learned routing, regenerates)
  and usage counters `models\*.totals.json`.
- **Update the engine:** `cd Basalt-Ada; git pull --ff-only`, then
  `.\build-basalt.ps1`, then restart via the shortcuts.
- **Version a settings change:** edit, `git add -A`, `git commit`. The
  `.gitignore` keeps the pack, logs, and generated state out.

## Notes

- No API key is set; reachability is limited by the config's `allowed-host`
  list. This repo is public: the live config (with tailnet addresses) is untracked; only the sanitized `.json.example` template is versioned. Keep real addresses, keys, and tokens out of commits.
- Remote (SSH) starts must be detached (`Win32_Process.Create`), or the
  server dies with the session. `.\serve-basalt.ps1` already guards against
  duplicate starts.
- No scheduled tasks are used; autostart is the login Startup shortcut only.

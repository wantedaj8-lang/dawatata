# SRBMiner deployment (GitHub → PowerShell one-liner)

Downloads `SRBMiner-Multi-3-9-4.zip`, extracts it to `%TEMP%`, then runs
`unmineable-btc-pearlpow-lpminer.bat`, which launches `SRBMiner-MULTI.exe`
(pearlhash → `pearlpow.unmineable.com:3333`).

## Files

| File | Purpose |
|---|---|
| `SRBMiner-Multi-3-9-4.zip` | The miner folder zipped. Upload this as a GitHub **Release asset**. |
| `run-miner.ps1` | Downloader/extractor/launcher. Upload this to the repo root. |

## Upload to GitHub (once)

1. Create the repo.
2. Upload `run-miner.ps1` to the repo root on `main`.
3. Create a Release tagged `v1.0` and attach `SRBMiner-Multi-3-9-4.zip` as a release asset.
   (GitHub's 25 MB limit applies only to files added via the browser into the repo.
   Release assets allow up to 2 GiB per file — the 33.72 MB zip fits easily.)
4. `$ZipUrl` in `run-miner.ps1` already points at this repo's `v1.0` Release asset
   (`https://github.com/wantedaj8-lang/dawatata/releases/download/v1.0/SRBMiner-Multi-3-9-4.zip`).

## Run it (one-liner)

From PowerShell on the machine you want to mine on:

```powershell
powershell -ExecutionPolicy Bypass -Command "iex ((New-Object Net.WebClient).DownloadString('https://raw.githubusercontent.com/wantedaj8-lang/dawatata/main/run-miner.ps1'))"
```

No script hosting needed — download the zip directly:

```powershell
$z = "$env:TEMP\SRBMiner-Multi-3-9-4.zip"; Invoke-WebRequest "https://github.com/wantedaj8-lang/dawatata/releases/download/v1.0/SRBMiner-Multi-3-9-4.zip" -OutFile $z; Expand-Archive $z $env:TEMP -Force; Set-Location "$env:TEMP\SRBMiner-Multi-3-9-4"; .\unmineable-btc-pearlpow-lpminer.bat
```

Local files (same folder):

```powershell
powershell -ExecutionPolicy Bypass -File .\run-miner.ps1 -ZipUrl .\SRBMiner-Multi-3-9-4.zip
```

Extract + verify only, without starting the miner:

```powershell
powershell -ExecutionPolicy Bypass -File .\run-miner.ps1 -ZipUrl .\SRBMiner-Multi-3-9-4.zip -DryRun
```

Stop mining with `Ctrl+C` in the miner window.

## ⚠️ Fix before uploading

In `unmineable-btc-pearlpow-lpminer.bat` the wallet value looks truncated:

```
--wallet rtalqr11
```

Put the full wallet address there before zipping/uploading, or the miner will
reject it / mine nowhere. The `cd /d "%~dp0"` line was added so the `.bat`
finds `SRBMiner-MULTI.exe` no matter where it's launched from.

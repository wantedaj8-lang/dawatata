<#
.SYNOPSIS
  Downloads SRBMiner-Multi-3-9-4.zip, extracts it, and runs
  unmineable-btc-pearlpow-lpminer.bat (which launches SRBMiner-MULTI.exe).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\run-miner.ps1

.EXAMPLE
  # Local zip (testing / offline):
  powershell -ExecutionPolicy Bypass -File .\run-miner.ps1 -ZipUrl .\SRBMiner-Multi-3-9-4.zip

.EXAMPLE
  # Extract + verify only, do not start the miner:
  powershell -ExecutionPolicy Bypass -File .\run-miner.ps1 -DryRun
#>
[CmdletBinding()]
param(
    # GitHub Release asset URL for the zip, or a local path to the zip.
    # After uploading to GitHub Releases, replace wantedaj8-lang/dawatata.
    [string]$ZipUrl = "https://github.com/wantedaj8-lang/dawatata/releases/download/v1.0/SRBMiner-Multi-3-9-4.zip",

    # Where the zip is extracted to's parent. Files land in %TEMP%.
    [string]$ExtractRoot = $env:TEMP,

    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

# PS 5.1 defaults can fail on modern TLS endpoints without this.
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$zipPath = Join-Path $env:TEMP "SRBMiner-Multi-3-9-4.zip"

if ($ZipUrl -match "^https?://") {
    Write-Host "[*] Downloading $ZipUrl"
    Invoke-WebRequest -Uri $ZipUrl -OutFile $zipPath -UseBasicParsing
    Write-Host "[*] Saved to $zipPath"
}
else {
    $zipPath = (Resolve-Path $ZipUrl).Path
    Write-Host "[*] Using local zip: $zipPath"
}

Write-Host "[*] Extracting to $ExtractRoot (overwriting)"
Expand-Archive -Path $zipPath -DestinationPath $ExtractRoot -Force

# Locate the launcher wherever the zip put it (top folder or zip root both work).
$expected = Join-Path $ExtractRoot "SRBMiner-Multi-3-9-4\unmineable-btc-pearlpow-lpminer.bat"
if (Test-Path $expected) {
    $bat = Get-Item $expected
}
else {
    $bat = Get-ChildItem -Path $ExtractRoot -Recurse -Filter "unmineable-btc-pearlpow-lpminer.bat" -ErrorAction SilentlyContinue |
        Sort-Object { $_.FullName.Length } | Select-Object -First 1
}
if (-not $bat) { throw "unmineable-btc-pearlpow-lpminer.bat not found after extraction." }

$minerDir = $bat.DirectoryName
$exe = Join-Path $minerDir "SRBMiner-MULTI.exe"
if (-not (Test-Path $exe)) { throw "SRBMiner-MULTI.exe not found next to the .bat in $minerDir" }

Write-Host "[+] Found: $exe"
Write-Host "[+] .bat : $($bat.FullName)"
Get-Content $bat.FullName | ForEach-Object { Write-Host "    | $_" }

if ($DryRun) {
    Write-Host "[DryRun] Extraction OK. Miner NOT started."
    return
}

# The .bat calls SRBMiner-MULTI.exe by bare name, so it must run from its own folder.
Write-Host "[*] Starting miner (Ctrl+C to stop)..."
Push-Location $minerDir
try {
    & ".\unmineable-btc-pearlpow-lpminer.bat"
}
finally {
    Pop-Location
}

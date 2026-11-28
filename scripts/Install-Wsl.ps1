. "$PSScriptRoot\common.ps1"

Write-Step 'WSL (latest kernel and default Ubuntu distribution)'

if (-not (Test-Command wsl)) { throw 'wsl.exe not found. Requires Windows 10 2004+ or Windows 11.' }

# wsl --status exits non-zero when the WSL optional components are missing.
$wslReady = $true
& wsl.exe --status *> $null
if ($LASTEXITCODE -ne 0) { $wslReady = $false }

if (-not $wslReady) {
    Write-Info 'WSL not set up, installing (Ubuntu, default distribution)'
    # --no-launch avoids opening a distro shell; the user creates the Linux
    # account themselves on first launch. A reboot may be required.
    Invoke-Native wsl.exe @('--install', '--no-launch') -OkExitCodes @(0, 3010)
    Write-Info 'If WSL asked for a reboot, reboot and run bootstrap.ps1 again.'
} else {
    Write-Info 'WSL already installed'
}

# Upgrade the WSL platform itself (kernel, GUI support) to the latest release.
Invoke-Native wsl.exe @('--update') -OkExitCodes @(0, 1)
Invoke-Native wsl.exe @('--set-default-version', '2') -OkExitCodes @(0, 1)

# wsl.exe writes UTF-16 here, which leaves NUL characters in the output.
$distros = (& wsl.exe --list --quiet 2>$null) -replace "`0", '' |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ }

if (-not $distros) {
    Write-Info 'no Linux distribution found, installing Ubuntu'
    Invoke-Native wsl.exe @('--install', '-d', 'Ubuntu', '--no-launch') -OkExitCodes @(0, 3010)
} else {
    Write-Info "distributions: $($distros -join ', ')"
}

Write-Done 'WSL current'

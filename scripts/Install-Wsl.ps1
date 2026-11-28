. "$PSScriptRoot\common.ps1"

Write-Step 'WSL (latest kernel and default Ubuntu distribution)'

if (-not (Test-Command wsl)) { throw 'wsl.exe not found. Requires Windows 10 2004+ or Windows 11.' }

# `wsl --version` fails when the WSL component is not installed. `wsl --status`
# can exit 0 in that state on newer WSL builds, so it is not used for this check.
& wsl.exe --version *> $null
$wslInstalled = ($LASTEXITCODE -eq 0)

if (-not $wslInstalled) {
    Write-Info 'WSL is not installed, running wsl.exe --install'
    # --no-launch avoids opening the distro shell; the user creates the Linux
    # account on first launch. WSL usually needs a reboot after this.
    Invoke-Native wsl.exe @('--install', '--no-launch') -OkExitCodes @(0, 3010)
    Write-Host ''
    Write-Host 'WSL was installed. Reboot now, then run bootstrap.cmd again to finish.' -ForegroundColor Yellow
    return
}

Write-Info 'WSL already installed'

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

# openssh-client provides ssh and ssh-keygen. Run as root so no password prompt
# appears. Keys are not generated here, so no key material is created by the script.
if ($distros) {
    $hasSsh = $true
    & wsl.exe --exec sh -c 'command -v ssh >/dev/null && command -v ssh-keygen >/dev/null' *> $null
    if ($LASTEXITCODE -ne 0) { $hasSsh = $false }

    if ($hasSsh) {
        Write-Info 'ssh and ssh-keygen already present in WSL'
    } else {
        Write-Info 'installing openssh-client in WSL'
        Invoke-Native wsl.exe @('-u', 'root', '--exec', 'sh', '-c',
            'apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y openssh-client')
    }
} else {
    Write-Info 'no distribution yet, openssh-client will be installed after the reboot and re-run'
}

Write-Done 'WSL current'

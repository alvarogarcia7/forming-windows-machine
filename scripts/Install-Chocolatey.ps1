. "$PSScriptRoot\common.ps1"

Write-Step 'Chocolatey'

if (Test-Command choco) {
    Write-Info 'already installed, upgrading to latest'
    Invoke-Native choco @('upgrade', 'chocolatey', '-y', '--no-progress')
} else {
    # Official install method from https://chocolatey.org/install
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
    Update-SessionPath
    if (-not (Test-Command choco)) { throw 'Chocolatey install finished but choco is not on PATH' }
    Write-Done 'installed'
}

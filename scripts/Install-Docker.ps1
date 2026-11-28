. "$PSScriptRoot\common.ps1"

Write-Step 'Docker Desktop (latest, WSL 2 backend)'

# Docker Desktop's default backend is WSL 2, so Install-Wsl.ps1 must run first.
if (-not (Test-Command wsl)) { throw 'wsl.exe not found. Run Install-Wsl.ps1 first.' }

$ok = @(0, 1641, 3010)  # 1641 and 3010 mean a reboot is requested
if (choco list --local-only --exact --limit-output docker-desktop) {
    Write-Info 'Docker Desktop present, upgrading if newer'
    Invoke-Native choco @('upgrade', 'docker-desktop', '-y', '--no-progress') -OkExitCodes $ok
} else {
    Write-Info 'Docker Desktop missing, installing'
    Invoke-Native choco @('install', 'docker-desktop', '-y', '--no-progress') -OkExitCodes $ok
}

Update-SessionPath

# The docker CLI only works once the Docker Desktop engine is running, and
# first launch needs a manual step (accepting the terms), so this only reports.
if (Test-Command docker) {
    & docker info *> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Done "Docker engine running: $(docker version --format '{{.Server.Version}}')"
    } else {
        Write-Info 'Docker Desktop is installed but the engine is not running.'
        Write-Info 'Start "Docker Desktop" once from the Start menu, accept the terms, then run: docker run hello-world'
        Write-Done 'Docker Desktop installed'
    }
} else {
    Write-Warning 'docker is not on PATH yet. Reboot or open a new terminal after the Docker Desktop install.'
}

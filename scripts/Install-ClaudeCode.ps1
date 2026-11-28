. "$PSScriptRoot\common.ps1"

Write-Step 'Claude Code (native Windows install, latest)'

$nativeBin = Join-Path $env:USERPROFILE '.local\bin'

if (Test-Command claude) {
    Write-Info 'claude already installed, updating to latest'
    Invoke-Native claude @('update')
} else {
    # Official native installer from https://code.claude.com/docs/en/setup.
    # Downloaded to a file first so a failed download stops the script.
    $installer = Join-Path $env:TEMP 'claude-install.ps1'
    Invoke-WebRequest -Uri 'https://claude.ai/install.ps1' -OutFile $installer -UseBasicParsing
    & $installer latest
    Remove-Item $installer -ErrorAction SilentlyContinue
}

# The installer may not add its directory to PATH; make sure it is there.
if (Test-Path (Join-Path $nativeBin 'claude.exe')) {
    if (Add-UserPathEntry $nativeBin) { Write-Info "added $nativeBin to user PATH" }
}

Update-SessionPath
if (-not (Test-Command claude)) {
    Write-Warning 'claude is not on PATH yet. Open a new terminal and check again.'
} else {
    Write-Done "Claude Code $((& claude --version) 2>$null)"
}

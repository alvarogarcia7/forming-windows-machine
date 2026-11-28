. "$PSScriptRoot\common.ps1"

Write-Step 'Doom Emacs (latest)'

Update-SessionPath
foreach ($tool in 'git', 'emacs', 'rg', 'fd') {
    if (-not (Test-Command $tool)) { throw "$tool not found. Run Install-ChocoPackages.ps1 first." }
}

# Doom expects HOME to point at the Windows profile, not AppData\Roaming.
if (-not [Environment]::GetEnvironmentVariable('HOME', 'User')) {
    [Environment]::SetEnvironmentVariable('HOME', $env:USERPROFILE, 'User')
    $env:HOME = $env:USERPROFILE
    Write-Info 'set user HOME to the profile directory'
}

$emacsDir = Join-Path $env:USERPROFILE '.emacs.d'
$doomRepo = 'https://github.com/doomemacs/doomemacs'

if (Test-Path (Join-Path $emacsDir '.git')) {
    Write-Info 'Doom checkout present, pulling latest'
    Invoke-Native git @('-C', $emacsDir, 'pull', '--ff-only')
} elseif (Test-Path $emacsDir) {
    throw "$emacsDir exists but is not a Doom checkout. Move it aside and run again."
} else {
    Write-Info 'cloning Doom Emacs'
    Invoke-Native git @('clone', '--depth', '1', $doomRepo, $emacsDir)
}

if (Add-UserPathEntry (Join-Path $emacsDir 'bin')) {
    Write-Info 'added Doom bin directory to user PATH'
}

# Doom's bin/doom is a shell script. Run it through Git for Windows' bash.
$bash = Join-Path $env:ProgramFiles 'Git\bin\bash.exe'
if (-not (Test-Path $bash)) { throw "Git Bash not found at $bash" }
$doomPosix = ($emacsDir -replace '\\', '/')

if (Test-Path (Join-Path $emacsDir '.local')) {
    Write-Info 'syncing and upgrading Doom packages'
    Invoke-Native $bash @('-lc', "'$doomPosix/bin/doom' sync -u")
} else {
    # First install. Doom's installer may ask questions, so it runs in the console.
    Write-Info 'first run: running doom install (may prompt in this window)'
    Invoke-Native $bash @('-lc', "'$doomPosix/bin/doom' install")
}

Write-Done 'Doom Emacs current. Start it with: emacs'

#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Sets up a Windows development machine. Safe to run repeatedly.

.DESCRIPTION
    Runs each step in order. Missing software is installed; existing software
    is upgraded to the latest release. Steps that need a reboot say so, and
    you run this script again afterwards.

    Order: Chocolatey -> packages (Git, VS Code, Neovim, Emacs, ripgrep, fd)
           -> WSL -> Docker Desktop -> Claude Code -> Doom Emacs

.EXAMPLE
    .\bootstrap.ps1
.EXAMPLE
    .\bootstrap.ps1 -SkipWsl -SkipDoom
#>
[CmdletBinding()]
param(
    [switch]$SkipChocolatey,
    [switch]$SkipPackages,
    [switch]$SkipWsl,
    [switch]$SkipDocker,
    [switch]$SkipClaudeCode,
    [switch]$SkipDoom
)

. "$PSScriptRoot\scripts\common.ps1"

$start = Get-Date

if (-not $SkipChocolatey) { & "$PSScriptRoot\scripts\Install-Chocolatey.ps1" }
if (-not $SkipPackages)   { & "$PSScriptRoot\scripts\Install-ChocoPackages.ps1" }
if (-not $SkipWsl)        { & "$PSScriptRoot\scripts\Install-Wsl.ps1" }
if (-not $SkipDocker)     { & "$PSScriptRoot\scripts\Install-Docker.ps1" }
if (-not $SkipClaudeCode) { & "$PSScriptRoot\scripts\Install-ClaudeCode.ps1" }
if (-not $SkipDoom)       { & "$PSScriptRoot\scripts\Install-DoomEmacs.ps1" }

$elapsed = (Get-Date) - $start
Write-Host ''
Write-Host "Finished in $([int]$elapsed.TotalSeconds)s." -ForegroundColor Green
Write-Host 'If any step asked for a reboot, reboot and run bootstrap.ps1 again.'

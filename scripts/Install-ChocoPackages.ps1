. "$PSScriptRoot\common.ps1"

Write-Step 'Chocolatey packages (install missing, upgrade existing to latest)'

if (-not (Test-Command choco)) { throw 'choco not found; run Install-Chocolatey.ps1 first' }

$listPath = Join-Path $PSScriptRoot '..\config\chocolatey-packages.txt'
$wanted = Get-Content $listPath |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith('#') }

# Map of package ID -> installed version, from one local query.
$installed = @{}
choco list --local-only --limit-output | ForEach-Object {
    $id, $version = $_ -split '\|', 2
    $installed[$id] = $version
}

$ok = @(0, 1641, 3010)  # 1641 and 3010 mean a reboot is requested
foreach ($id in $wanted) {
    if ($installed.ContainsKey($id)) {
        Write-Info "$id $($installed[$id]) present, upgrading if newer"
        Invoke-Native choco @('upgrade', $id, '-y', '--no-progress') -OkExitCodes $ok
    } else {
        Write-Info "$id missing, installing"
        Invoke-Native choco @('install', $id, '-y', '--no-progress') -OkExitCodes $ok
    }
}

Update-SessionPath
Write-Done 'all packages current'

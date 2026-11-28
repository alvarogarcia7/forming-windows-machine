# form-windows-machine

PowerShell scripts that set up a Windows development machine:

| Component | How it is installed |
|---|---|
| Chocolatey | Official installer, then self-upgrade |
| Git, VS Code, Neovim, Emacs, ripgrep, fd | Chocolatey (`config/chocolatey-packages.txt`) |
| WSL 2 + Ubuntu | `wsl --install`, then `wsl --update` |
| Docker Desktop (with Docker CLI, WSL 2 backend) | Chocolatey `docker-desktop`, after WSL |
| Claude Code (native) | Official installer `https://claude.ai/install.ps1`, then `claude update` |
| Doom Emacs | `git clone` of `doomemacs/doomemacs` into `%USERPROFILE%\.emacs.d`, then `doom sync -u` |

## Usage

Open PowerShell or Command Prompt as Administrator, then:

```powershell
Set-Location path\to\form-windows-machine
.\bootstrap.cmd
```

`bootstrap.cmd` runs `bootstrap.ps1` with `-ExecutionPolicy Bypass`, for this run only. Windows blocks `.ps1` files by default with *"running scripts is disabled on this system"*, so run the script directly with the same flag if you prefer:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\bootstrap.ps1
```

The bypass applies to this process only. It does not change the machine's policy.

Skip steps with `-SkipChocolatey`, `-SkipPackages`, `-SkipWsl`, `-SkipDocker`,
`-SkipClaudeCode` or `-SkipDoom`.

If the run asks for a reboot (usually the first WSL install), reboot and run
`bootstrap.ps1` again.

## Repeatable

Each script checks the current state before acting:

- Chocolatey, packages (including Caffeine) and Claude Code are installed when missing and upgraded to the latest version when present.
- WSL is installed only if missing. `wsl --update` runs every time. `openssh-client` (ssh, ssh-keygen) is installed in WSL only if missing; no SSH keys are generated.
- Doom is cloned only if missing. Later runs pull the latest and sync packages.
- PATH entries and the `HOME` variable are added only when absent.

Running the scripts again on an up-to-date machine changes nothing but takes time to check each package.

## Latest versions

Nothing is pinned. Every run moves software to the newest release available
from its source. That is the goal here, but it means a rerun can change
versions. To pin a Chocolatey package, add `--version=<x.y.z>` in
`scripts/Install-ChocoPackages.ps1`.

## Manual steps

The scripts do not sign you in to anything. After they finish:

- Run `claude` once and log in.
- Open VS Code and sign in to its settings sync if you use it.
- Set up WSL's Linux user on first launch of Ubuntu.
- Start Docker Desktop once from the Start menu and accept its terms. Then `docker run hello-world` confirms the engine works. Docker Desktop's license may require a paid subscription for some organizations; check it before using it at work.

## Notes

- No credentials, tokens or machine-specific secrets are stored in this repository. Keep it that way: do not commit `.env` files, tokens or private keys.
- Doom's own config lives in `%USERPROFILE%\.doom.d`, which is outside this repo. Put your personal config there or in a separate repo.
- Doom on Windows runs its `bin/doom` script through Git for Windows' bash. Upstream recommends this setup.

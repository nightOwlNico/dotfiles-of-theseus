# Shell

## Installation

### Pop!\_OS - Zsh

https://github.com/zsh-users/zsh
https://zsh.sourceforge.io/

```bash
sudo apt install zsh
```

Set Zsh as the default login shell.

```bash
chsh --shell "$(command -v zsh)"
```

Log out and log back in for the login shell change to take effect.

### Windows - PowerShell

https://github.com/PowerShell/PowerShell
https://learn.microsoft.com/en-us/powershell/
https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows

```powershell
winget install --id Microsoft.PowerShell --exact --source winget
```

<!--
PowerShell 7 (pwsh.exe) is installed alongside, rather than replacing,
the preinstalled Windows PowerShell 5.1 (powershell.exe).

Use PowerShell 7 for the remainder of the workstation setup.
-->

## Symlinking

<!--
Shell Configuration Locations

The environment-specific shell configurations are stored in:

    Pop!_OS - Zsh:
        ~/dotfiles-of-theseus/environments/pop-os-zsh/.zshrc

    Windows - PowerShell:
        ~/dotfiles-of-theseus/environments/windows-powershell/powershell.ps1

They are symbolically linked to:

    Pop!_OS - Zsh:
        ~/.zshrc

    Windows - PowerShell:
        $PROFILE
        (Typically ~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1)

These destinations were selected because they are the native
interactive shell configuration locations for Zsh and PowerShell.

Official Zsh startup file documentation:
https://zsh.sourceforge.io/Doc/Release/Files.html
https://zsh.sourceforge.io/Intro/intro_3.html

Zsh reads $ZDOTDIR/.zshrc when starting an interactive shell.
If ZDOTDIR is undefined, Zsh uses $HOME instead.

This repository intentionally leaves ZDOTDIR undefined to use
Zsh's native configuration location.

Official PowerShell profile documentation:
https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_profiles

PowerShell supports four profile scopes, executed in this order:

    1. All Users, All Hosts
    2. All Users, Current Host
    3. Current User, All Hosts
    4. Current User, Current Host

This repository uses the Current User, Current Host profile,
represented by the $PROFILE automatic variable.

Using $PROFILE instead of a hardcoded path accommodates different
Windows user accounts and relocated Documents directories.

Run the Windows symlinking commands from a regular PowerShell 7
console session, such as within WezTerm or Windows Terminal,
rather than Windows PowerShell 5.1 or the VS Code PowerShell
extension's Integrated Console, which use different profile paths.

Unlike WezTerm or Visual Studio Code, shell configuration scripts
are executed during shell initialization rather than continuously
monitored for changes.

Changes take effect when starting a new shell or manually sourcing
the updated configuration.

No additional configuration reload watcher is necessary.
-->

### Pop!\_OS - Zsh

```zsh
ln --symbolic --no-target-directory "$HOME/dotfiles-of-theseus/environments/pop-os-zsh/.zshrc" "$HOME/.zshrc"
```

### Windows - PowerShell

```powershell
New-Item -ItemType Directory -Path (Split-Path -Parent "$PROFILE") -Force
```

```powershell
New-Item -ItemType SymbolicLink -Path "$PROFILE" -Target "$HOME\dotfiles-of-theseus\environments\windows-powershell\powershell.ps1"
```

<!--
Both symlinking commands intentionally omit overwrite flags.
Existing destination files, directories, and symbolic links must not
be automatically replaced.

On Linux, --no-target-directory ensures that the destination is treated
as the exact symbolic link location, rather than a directory in which
to create the symbolic link.

Both commands can create dangling symbolic links if their target files
do not exist.

GNU ln documentation:
https://www.gnu.org/software/coreutils/manual/html_node/ln-invocation.html

PowerShell New-Item documentation:
https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/new-item
-->

## Reloading

### Pop!\_OS - Zsh

```zsh
source "$HOME/.zshrc"
```

### Windows - PowerShell

```powershell
. "$PROFILE"
```

<!--
Sourcing the configuration executes the updated script within the
current shell session.

This does not necessarily remove previously defined aliases,
functions, environment variables, or event handlers.

Starting a fresh shell session is preferable when testing significant
configuration changes.
-->

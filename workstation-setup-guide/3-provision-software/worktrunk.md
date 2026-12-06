# Worktrunk

https://github.com/max-sixty/worktrunk
https://worktrunk.dev/

## Installation

https://worktrunk.dev/#install

### Pop!\_OS - Zsh

Install using Cargo (requires Rust and Cargo to be installed):

```zsh
cargo install worktrunk
```

Alternatively, use the prebuilt Linux binaries or installation script
provided with the latest release:
https://github.com/max-sixty/worktrunk/releases/latest

### Windows - PowerShell

```powershell
winget install --id max-sixty.worktrunk --exact --source winget
```

<!--
On Windows, wt.exe conflicts with the Windows Terminal execution alias.

Worktrunk's WinGet package additionally provides git-wt.exe to avoid
this conflict.

To use wt directly, disable the Windows Terminal execution aliases
(Terminal and Terminal Preview) under:

Settings > Apps > Advanced app settings > App execution aliases

Official documentation:
https://worktrunk.dev/#install
-->

## Shell Integration

https://worktrunk.dev/shell-integration/
https://worktrunk.dev/config/#manual-setup

<!--
Shell integration allows Worktrunk to change the current shell's
working directory and provides shell completion.

The initialization commands should be maintained in the Git-managed
shell configuration files rather than automatically appended using
wt config shell install.

This avoids unnecessary modifications to the shell configurations.
Restart the shell after installing Worktrunk.
-->

### Pop!\_OS - Zsh

Ensure the following is included in `.zshrc`:

```zsh
eval "$(wt config shell init zsh)"
```

### Windows - PowerShell

Ensure the following is included in the PowerShell profile:

```powershell
if (Get-Command wt -ErrorAction SilentlyContinue) { Invoke-Expression (& wt config shell init powershell | Out-String) }
```

<!--
The above assumes the Windows Terminal execution alias has been disabled
and wt resolves to Worktrunk rather than Windows Terminal.
-->

## Symlinking

<!--
Worktrunk Configuration Location

The Windows-specific Worktrunk configuration is stored in:
    ~/dotfiles-of-theseus/environments/windows-powershell/worktrunk.toml

It is symbolically linked to:
    %APPDATA%\worktrunk\config.toml

Worktrunk's documented default user configuration locations are:

    Linux:
        ~/.config/worktrunk/config.toml
        (or $XDG_CONFIG_HOME/worktrunk/config.toml if defined)

    Windows:
        %APPDATA%\worktrunk\config.toml

Unlike some other applications, Worktrunk uses different native
configuration locations on Linux and Windows.

Official Worktrunk configuration documentation:
https://worktrunk.dev/config/#configuration-files

Official configuration file example:
https://github.com/max-sixty/worktrunk/blob/main/dev/config.example.toml

Worktrunk also supports overriding its user configuration location
using the WORKTRUNK_CONFIG_PATH environment variable or the --config
command-line option.

This repository intentionally uses native configuration discovery
rather than overriding the configuration location.

Worktrunk distinguishes between user and project configurations:

    User configuration:
        Platform-specific worktrunk/config.toml

    Project configuration:
        .config/wt.toml within an individual Git repository

Only the user configuration is managed by this symbolic link.

Worktrunk's generated state, command approvals, caches, and logs
should remain managed by Worktrunk rather than tracked in this
dotfiles repository.

Worktrunk reads its configuration when invoked, so no additional
configuration reload watcher is necessary.

The destination's parent directory must exist before creating
the symbolic link.
-->

### Pop!\_OS - Zsh

TODO: Establish the Pop!\_OS Worktrunk configuration.

<!--
Native configuration destination:
    ~/.config/worktrunk/config.toml

Determine whether the existing Windows configuration can be shared
across both operating systems before creating the symbolic link.
-->

### Windows - PowerShell

```powershell
New-Item -ItemType Directory -Path "$env:APPDATA\worktrunk" -Force
```

```powershell
New-Item -ItemType SymbolicLink -Path "$env:APPDATA\worktrunk\config.toml" -Target "$HOME\dotfiles-of-theseus\environments\windows-powershell\worktrunk.toml"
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

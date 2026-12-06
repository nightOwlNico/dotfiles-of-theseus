# LSD

https://github.com/lsd-rs/lsd

## Installation

https://github.com/lsd-rs/lsd#installing-with-a-package-manager

### Pop!\_OS - Zsh

Ubuntu 23.04 (or later) --> apt

### Windows - PowerShell

Windows --> winget

## Symlinking

<!--
LSD Configuration Location

The shared LSD configuration is stored in:
    ~/dotfiles-of-theseus/environments/shared/lsd.yaml

It is symbolically linked to:
    ~/.config/lsd/config.yaml

This destination was selected because it is a natively supported
configuration location on both Linux and Windows, allowing for a
consistent configuration location across both operating systems.

Official LSD configuration documentation:
https://github.com/lsd-rs/lsd#config-file-locations

LSD's current configuration directory search order is:

    Linux:
        1. $HOME/.config/lsd
        2. $XDG_CONFIG_HOME/lsd

    Windows:
        1. %USERPROFILE%\.config\lsd
        2. %APPDATA%\lsd

This search order is also confirmed by the implementation of the
config_paths() function in LSD's source code:
https://github.com/lsd-rs/lsd/blob/main/src/config_file.rs

Older versions of LSD may only support the XDG configuration directory
on Linux and the APPDATA configuration directory on Windows.

LSD supports both config.yaml and config.yml. This repository uses
config.yaml as the symbolic link filename, while retaining the more
descriptive lsd.yaml filename within the repository.

LSD also supports overriding its configuration location using the
--config-file command-line option. This repository intentionally
uses native configuration discovery instead.

LSD reads its configuration each time it is invoked, so no additional
configuration reload watcher is necessary.

The ~/.config/lsd directory must exist before creating the symbolic link.
-->

### Pop!\_OS - Zsh

```zsh
mkdir --parents "$HOME/.config/lsd"
```

```zsh
ln --symbolic --no-target-directory "$HOME/dotfiles-of-theseus/environments/shared/lsd.yaml" "$HOME/.config/lsd/config.yaml"
```

### Windows - PowerShell

```powershell
New-Item -ItemType Directory -Path "$HOME\.config\lsd" -Force
```

```powershell
New-Item -ItemType SymbolicLink -Path "$HOME\.config\lsd\config.yaml" -Target "$HOME\dotfiles-of-theseus\environments\shared\lsd.yaml"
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

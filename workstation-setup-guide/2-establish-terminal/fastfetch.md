# Fastfetch

https://github.com/fastfetch-cli/fastfetch

## Installation

https://github.com/fastfetch-cli/fastfetch#installation

### Pop!\_OS - Zsh

https://github.com/fastfetch-cli/fastfetch#linux

<!--
Fastfetch is available through the standard Ubuntu package repositories
starting with Ubuntu 25.04.

Pop!_OS 24.04 LTS is based on the Ubuntu 24.04 generation, so use the
Fastfetch PPA, which supports Ubuntu 22.04 and newer.

PPA:
https://launchpad.net/~zhangsongcui3371/+archive/ubuntu/fastfetch
-->

```zsh
sudo add-apt-repository ppa:zhangsongcui3371/fastfetch
```

```zsh
sudo apt update
```

```zsh
sudo apt install fastfetch
```

### Windows - PowerShell

https://github.com/fastfetch-cli/fastfetch#windows

```powershell
winget install --id Fastfetch-cli.Fastfetch --exact --source winget
```

## Symlinking

<!--
Fastfetch Configuration Location

The shared Fastfetch configuration is stored in:
    ~/dotfiles-of-theseus/environments/shared/fastfetch.jsonc

It is symbolically linked to:
    ~/.config/fastfetch/config.jsonc

This destination was selected because it is Fastfetch's documented
default configuration location and is natively supported on both
Linux and Windows.

Official Fastfetch documentation:

"The default configuration file is located at
~/.config/fastfetch/config.jsonc"

Source:
https://github.com/fastfetch-cli/fastfetch/wiki/Configuration

Fastfetch's current configuration directory search order on Windows
when running natively from PowerShell is:

    1. %USERPROFILE%\.config\
    2. %ProgramData%\
    3. %APPDATA%\
    4. %LOCALAPPDATA%\
    5. %USERPROFILE%\

Fastfetch looks for fastfetch/config.jsonc within these directories
and uses the first configuration file it finds.

This search order is confirmed by the getConfigDirs() function
in Fastfetch's Windows source code:
https://github.com/fastfetch-cli/fastfetch/blob/dev/src/common/impl/FFPlatform_windows.c

On Linux, Fastfetch also respects XDG configuration directory settings.

The actual configuration search paths for either operating system
can be inspected using:

    fastfetch --list-config-paths

Although Windows also supports a machine-wide configuration in
%ProgramData%\fastfetch\config.jsonc, this repository prefers the
per-user configuration location for portability and consistency
across operating systems.

Fastfetch supports overriding its configuration location using the
--config command-line option. This repository intentionally uses
native configuration discovery instead.

Fastfetch reads its configuration each time it is invoked, so no
additional configuration reload watcher is necessary.

The ~/.config/fastfetch directory must exist before creating
the symbolic link.
-->

### Pop!\_OS - Zsh

```zsh
mkdir --parents "$HOME/.config/fastfetch"
```

```zsh
ln --symbolic --no-target-directory "$HOME/dotfiles-of-theseus/environments/shared/fastfetch.jsonc" "$HOME/.config/fastfetch/config.jsonc"
```

### Windows - PowerShell

```powershell
New-Item -ItemType Directory -Path "$HOME\.config\fastfetch" -Force
```

```powershell
New-Item -ItemType SymbolicLink -Path "$HOME\.config\fastfetch\config.jsonc" -Target "$HOME\dotfiles-of-theseus\environments\shared\fastfetch.jsonc"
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

# Fastfetch

https://github.com/fastfetch-cli/fastfetch

## Installation

https://github.com/fastfetch-cli/fastfetch#installation

### Pop!\_OS - Zsh

https://github.com/fastfetch-cli/fastfetch#linux

<!--
Fastfetch is available through the standard Ubuntu package repositories
starting with Ubuntu 25.04.

Pop!_OS 24.04 LTS is based on Ubuntu 24.04 (Noble), so the official
upstream AMD64 Debian package was installed as a temporary solution.

The commands below were used to install Fastfetch 2.72.0 on Pop!_OS
24.04 LTS. The system architecture was confirmed to be amd64 using:

    dpkg --print-architecture

Installing the local .deb through APT registers Fastfetch with the
system package manager without adding a PPA or any additional
APT repositories. The downloaded installer can be deleted afterward.

The upstream package does not receive new releases automatically
through APT while no suitable repository version is available.
-->

#### Pop!\_OS 24.04 LTS - Temporary Installation

```zsh
cd "$HOME/Downloads"
curl -fLO https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-amd64.deb
sudo apt install ./fastfetch-linux-amd64.deb
rm fastfetch-linux-amd64.deb
```

#### Pop!\_OS 26.04 LTS - Native APT Installation

<!--
After upgrading to Pop!_OS 26.04 LTS, remove the previously installed
upstream Debian package before installing Fastfetch from the native
APT repositories. This avoids retaining the upstream version if it
is newer than the version provided by the distribution.

The purge command can also be used independently to uninstall the
upstream package on Pop!_OS 24.04 LTS.

Purging Fastfetch does not remove the user-managed configuration or
symbolic link in ~/.config/fastfetch/.

Once installed from the native repositories, Fastfetch is eligible
for updates through the normal APT system update process.
-->

```zsh
sudo apt purge fastfetch
sudo apt update
sudo apt install fastfetch
```

<!--
Verify that the installed version is available from the configured
APT repositories using:

    apt-cache policy fastfetch
-->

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

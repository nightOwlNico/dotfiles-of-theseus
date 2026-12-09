# Starship

https://github.com/starship/starship
https://starship.rs/

## Installation

https://starship.rs/guide/#step-1-install-starship

### Pop!\_OS - Zsh

https://starship.rs/guide/#step-1-install-starship

<!--
Starship is available through the standard Ubuntu package repositories
starting with Ubuntu 25.04.

Pop!_OS 24.04 LTS is based on Ubuntu 24.04 (Noble), so the official
upstream installation script was used as a temporary solution.

By default, the installation script installs the Starship executable
at /usr/local/bin/starship.

This installation method does not add a PPA or any additional APT
repositories, and the executable is not managed by APT.

The upstream installation does not receive automatic updates through
APT. Updating it requires rerunning the official installation script.

Official installation and uninstallation documentation:
https://starship.rs/guide/
https://starship.rs/faq/
-->

#### Pop!\_OS 24.04 LTS - Temporary Installation

```zsh
curl -sS https://starship.rs/install.sh | sh
```

#### Pop!\_OS 26.04 LTS - Native APT Installation

<!--
After upgrading to Pop!_OS 26.04 LTS, remove the previously installed
upstream executable before installing Starship from the native
APT repositories.

This prevents the manually installed executable in /usr/local/bin
from taking precedence over the APT-managed executable in /usr/bin.

Before removing the upstream executable, confirm its location using:

    type -a starship

The removal command below assumes the default installation location
of /usr/local/bin/starship.

The removal command can also be used independently to uninstall the
upstream executable on Pop!_OS 24.04 LTS.

The shared configuration file, symbolic link, cache directory, and
Zsh initialization command are intentionally retained during migration.

Once installed from the native repositories, Starship is eligible
for updates through the normal APT system update process.
-->

```zsh
sudo rm /usr/local/bin/starship
sudo apt update
sudo apt install starship
```

<!--
Verify that the APT-managed executable is being used with:

    type -a starship

The expected executable location is /usr/bin/starship.

Verify that the executable is managed by the package manager using:

    dpkg -S /usr/bin/starship

Verify that the installed version is available from the configured
APT repositories using:

    apt-cache policy starship
-->

### Windows - PowerShell

Windows --> winget

## Symlinking

<!--
Starship Configuration Location

The shared Starship configuration is stored in:
    ~/dotfiles-of-theseus/environments/shared/starship.toml

It is symbolically linked to:
    ~/.config/starship.toml

This destination was selected because it is Starship's documented
default configuration location on both Linux and Windows.

Official Starship documentation:

"To get started configuring starship, create the following file:
~/.config/starship.toml."

Source:
https://starship.rs/config/#configuration

The default location is also confirmed by the get_config_path_os()
function in Starship's source code:
https://github.com/starship/starship/blob/main/src/context/mod.rs

STARSHIP_CONFIG and STARSHIP_CACHE are optional environment variables
that override Starship's default configuration and logging locations,
respectively.

This repository intentionally leaves both variables undefined so that
Starship uses its native locations:

    Configuration: ~/.config/starship.toml
    Cache/logging: ~/.cache/starship/

The configuration file is managed through a symbolic link, while the
cache directory is automatically managed by Starship.

Official logging documentation:
https://starship.rs/config/#logging

Starship normally reads its configuration each time a new prompt is
generated, so no additional configuration reload watcher is necessary.

The ~/.config directory must exist before creating the symbolic link.
-->

### Pop!\_OS - Zsh

```zsh
mkdir --parents "$HOME/.config"
```

```zsh
ln --symbolic --no-target-directory "$HOME/dotfiles-of-theseus/environments/shared/starship.toml" "$HOME/.config/starship.toml"
```

### Windows - PowerShell

```powershell
New-Item -ItemType Directory -Path "$HOME\.config" -Force
```

```powershell
New-Item -ItemType SymbolicLink -Path "$HOME\.config\starship.toml" -Target "$HOME\dotfiles-of-theseus\environments\shared\starship.toml"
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

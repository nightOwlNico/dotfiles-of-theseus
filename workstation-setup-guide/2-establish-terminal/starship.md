# Starship

https://github.com/starship/starship
https://starship.rs/

## Installation

https://starship.rs/guide/#step-1-install-starship

### Pop!\_OS - Zsh

Linux --> Ubuntu 25.04+
(Pop!\_OS 24.04 LTS is based on the Ubuntu 24.04 generation)
(??? So use another method until Pop!\_OS 26+ ???)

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

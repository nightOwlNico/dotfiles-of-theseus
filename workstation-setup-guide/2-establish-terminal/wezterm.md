# WezTerm

https://github.com/wezterm/wezterm
https://wezterm.org/index.html

## Installation

https://wezterm.org/installation.html

### Pop!\_OS - Zsh

(make sure to install 'nightly' build)
https://wezterm.org/install/linux.html#using-the-apt-repo

### Windows - PowerShell

(make sure to install 'nightly' build)
https://wezterm.org/install/windows.html#for-winget-users

## Symlinking

<!--
WezTerm Configuration Location

The shared WezTerm configuration is stored in:
    ~/dotfiles-of-theseus/environments/shared/wezterm.lua

It is symbolically linked to:
    ~/.wezterm.lua

This destination was selected because it is the location recommended by
both the official WezTerm documentation and WezTerm's creator, Wez Furlong,
for single-file configurations across all operating systems.

Wez Furlong (March 5, 2023):

"As the docs say, I recommend that you put `.wezterm.lua` in your home directory on all operating systems."

Source:
https://github.com/wezterm/wezterm/discussions/3195

Official WezTerm configuration documentation:
https://wezterm.org/config/files.html#configuration-files

Although WezTerm also supports ~/.config/wezterm/wezterm.lua, that location
is particularly useful for more complex configurations spanning multiple
files. This repository uses a single shared WezTerm configuration file,
so ~/.wezterm.lua is preferred.
-->

### Pop!\_OS - Zsh

```zsh
ln --symbolic --no-target-directory "$HOME/dotfiles-of-theseus/environments/shared/wezterm.lua" "$HOME/.wezterm.lua"
```

### Windows - PowerShell

```powershell
New-Item -ItemType SymbolicLink -Path "$HOME\.wezterm.lua" -Target "$HOME\dotfiles-of-theseus\environments\shared\wezterm.lua"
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

# dotfiles-of-theseus
An ever-evolving development environment, one dotfile at a time

## Git

```
git config --global user.name "nightOwlNico"
```

Found email from []
```
git config --global user.email "77067922+nightOwlNico@users.noreply.github.com"
```

## Symlinking

### Prerequisites

- Clone `dotfiles-of-theseus` directly into your home directory (`~/dotfiles-of-theseus`).
- Ensure the source configuration files exist before creating symbolic links.
- Back up or remove any existing destination files before creating symbolic links.
- On Windows, enable Developer Mode or use an elevated PowerShell session if required.

### WezTerm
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

#### Pop!_OS - Zsh

```zsh
ln --symbolic --no-target-directory "$HOME/dotfiles-of-theseus/environments/shared/wezterm.lua" "$HOME/.wezterm.lua"
```

#### Windows - PowerShell

```powershell
New-Item -ItemType SymbolicLink -Path "$HOME\.wezterm.lua" -Target "$HOME\dotfiles-of-theseus\environments\shared\wezterm.lua"
```
# Visual Studio Code

https://github.com/microsoft/vscode
https://code.visualstudio.com/

## Installation

https://code.visualstudio.com/download

### Pop!\_OS - Zsh

https://code.visualstudio.com/docs/setup/linux
https://code.visualstudio.com/docs/setup/linux#_debian-and-ubuntu-based-distributions

Install the official Microsoft .deb package.

<!--
Pop!_OS also provides its own code package.

To prioritize the official Microsoft APT repository, if desired,
follow the instructions under "VS Code not updating on Debian/Ubuntu":
https://code.visualstudio.com/docs/setup/linux
-->

### Windows - PowerShell

https://code.visualstudio.com/docs/setup/windows

```powershell
winget install --id Microsoft.VisualStudioCode --exact --source winget
```

## Symlinking

<!--
Visual Studio Code Configuration Location

The shared Visual Studio Code configuration is stored in:
    ~/dotfiles-of-theseus/environments/shared/vscode.settings.jsonc

It is symbolically linked to:

    Linux:
        ~/.config/Code/User/settings.json

    Windows:
        %APPDATA%\Code\User\settings.json

These destinations were selected because they are Visual Studio Code's
documented native user settings locations for the respective operating
systems.

Official Visual Studio Code configuration documentation:
https://code.visualstudio.com/docs/configure/settings#_user-settingsjson-location

Although Visual Studio Code names its native settings file settings.json,
it uses the JSON with Comments (JSONC) format, which supports single-line
comments, block comments, and trailing commas.

The repository uses the more descriptive vscode.settings.jsonc filename
to identify both the application and the actual configuration format.

The symbolic link retains the settings.json filename expected by
Visual Studio Code.

Official JSON with Comments documentation:
https://code.visualstudio.com/docs/languages/json#_json-with-comments

Visual Studio Code explicitly supports watching symlinked user settings
files for changes.

Relevant issue:
https://github.com/microsoft/vscode/issues/118134

Configuration watcher implementation:
https://github.com/microsoft/vscode/blob/main/src/vs/platform/configuration/common/configurationModels.ts

Visual Studio Code also avoids atomic file replacement when writing
through symbolic links, allowing changes made through its native JSON
settings editor or graphical Settings interface to update the actual
Git-managed configuration without replacing the symbolic link.

Related issues:
https://github.com/microsoft/vscode/issues/194856
https://github.com/microsoft/vscode/issues/195539

Filesystem write implementation:
https://github.com/microsoft/vscode/blob/main/src/vs/platform/files/node/diskFileSystemProvider.ts

No additional configuration reload watcher should be necessary.

These symbolic links manage the default profile's user settings,
not project-specific .vscode/settings.json files, separate profile
settings, or remote environment settings.

The destination's parent directory must exist before creating
the symbolic link.
-->

### Pop!\_OS - Zsh

```zsh
mkdir --parents "$HOME/.config/Code/User"
```

```zsh
ln --symbolic --no-target-directory "$HOME/dotfiles-of-theseus/environments/shared/vscode.settings.jsonc" "$HOME/.config/Code/User/settings.json"
```

### Windows - PowerShell

```powershell
New-Item -ItemType Directory -Path "$env:APPDATA\Code\User" -Force
```

```powershell
New-Item -ItemType SymbolicLink -Path "$env:APPDATA\Code\User\settings.json" -Target "$HOME\dotfiles-of-theseus\environments\shared\vscode.settings.jsonc"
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

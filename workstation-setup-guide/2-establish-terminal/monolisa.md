# MonoLisa

The `external-resources/monolisa/` directory is the designated
location for downloading, extracting, maintaining, and versioning
the MonoLisa fonts used by dotfiles-of-theseus.

Both MonoLisa Code and MonoLisa Text are maintained locally as
variable TrueType fonts.

- MonoLisa Code: Monospaced typeface for source code and terminals.
- MonoLisa Text: Proportional typeface for general-purpose text.

## Upstream resources

- Website: https://www.monolisa.dev/
- Releases: https://www.monolisa.dev/releases
- FAQ: https://www.monolisa.dev/faq
- Installation: https://www.monolisa.dev/faq#how-to-install-the-typeface

## Directory conventions

Each release must be placed inside a directory named exactly after
its upstream release version, prefixed with `v`.

Preserve the original downloaded ZIP filenames and extracted
directory names.

Example:

```text
external-resources/
└── monolisa/
    ├── .gitignore
    ├── README.md
    └── v3.001/
        ├── README.md
        ├── MonoLisaCode.zip
        ├── MonoLisaText.zip
        ├── MonoLisaCode/
        │   ├── README.md
        │   └── ttf/
        │       ├── MonoLisaCodeItalic.ttf
        │       └── MonoLisaCodeUpright.ttf
        └── MonoLisaText/
            ├── README.md
            └── ttf/
                ├── MonoLisaTextItalic.ttf
                └── MonoLisaTextUpright.ttf
```

The original ZIP archives and extracted distributions are retained
locally for reference and reinstallation.

The four variable TrueType font files provide the upright and
italic variants of both MonoLisa Code and MonoLisa Text.

Separate static font files for individual font weights are not
necessary when using these variable fonts.

Only one fully deployed release should normally be retained
after all workstations have been upgraded.

## Git tracking and licensing

MonoLisa is commercially licensed software.

Downloaded ZIP archives, extracted distributions, font files,
and accompanying upstream documentation must not be committed
to Git.

The [.gitignore](.gitignore) file in this directory excludes
everything except:

- The parent .gitignore.
- This parent README.md.
- The installation ledger README.md directly inside each
  version directory.

The ignore rules are independent of the downloaded filenames
and extracted directory structure.

Git synchronizes the installation documentation and version-specific
ledgers, but does not synchronize the licensed fonts themselves.

Each workstation must independently obtain its licensed fonts.

## Installation conventions

Install MonoLisa using the native font installation mechanisms
provided by each operating system.

Use current-user installation rather than system-wide installation
unless there is a specific reason to make the fonts available
to other user accounts.

| Environment | Current-user font location                |
| ----------- | ----------------------------------------- |
| Pop!\_OS    | `~/.local/share/fonts/`                   |
| Windows     | `%LOCALAPPDATA%\Microsoft\Windows\Fonts\` |

The installed fonts are independent copies of the downloaded
distribution.

Symbolic links are intentionally not used.

This allows obsolete release directories to be removed without
affecting installed fonts.

## Installing or upgrading MonoLisa

> [!IMPORTANT]
> Remove all previously installed MonoLisa fonts before installing
> a replacement release.
>
> Multiple installed versions of the same font family may cause
> applications to select an unintended version.
>
> The intended result is for the selected release to be the sole
> installed version of both MonoLisa Code and MonoLisa Text.

Official upstream installation and replacement guidance:

https://www.monolisa.dev/faq#how-to-install-the-typeface

### 1. Download and extract the selected release

Visit:

https://www.monolisa.dev/

Access the licensed downloads through My Orders.

1. Review the release notes.
2. Create a version directory inside `external-resources/monolisa/`.
3. Create its version-specific installation ledger README.md.
4. Download MonoLisa Code and MonoLisa Text as variable TrueType fonts.
5. Preserve the original downloaded ZIP filenames.
6. Extract both ZIP archives alongside their original ZIP files.
7. Confirm that both upright and italic font files are present
   for each font family.

If the upstream distribution structure or filenames change,
adjust the installation instructions accordingly.

Retain the previous release directory until the replacement
fonts have been successfully installed and verified.

### 2. Close applications using MonoLisa

Completely close applications that may currently be using MonoLisa,
including WezTerm and Visual Studio Code.

This helps release font file handles and prevents applications
from continuing to use previously loaded font information.

Use a separate terminal application that does not depend on
MonoLisa when performing the following maintenance procedure.

## Pop!\_OS - Zsh

### Official documentation

GNOME Fonts provides graphical font preview and installation:

https://apps.gnome.org/FontViewer/

System76 documents the native current-user font installation
location in its font repository:

https://github.com/pop-os/fonts#installation

Additional Linux font installation documentation:

https://wiki.debian.org/Fonts

Fontconfig documentation:

https://fontconfig.pages.freedesktop.org/fontconfig/fontconfig-user.html

Graphical font installation is preferred for this workstation.
Manual installation into the native font directory remains
available as an alternative.

### 3. Identify previously installed MonoLisa fonts

List all MonoLisa fonts visible to Fontconfig:

```zsh
fc-list --format '%{family}\t%{file}\n' | grep -i monolisa | sort -u
```

Inspect the reported family names and installed file paths.

Common font installation locations include:

```text
~/.local/share/fonts/
~/.fonts/
/usr/local/share/fonts/
/usr/share/fonts/
```

The `~/.fonts/` directory is a legacy per-user font location.

The standard modern per-user location is `~/.local/share/fonts/`,
assuming the default XDG data directory has not been overridden.

Inspect any additional font locations reported by Fontconfig.

### 4. Uninstall all previously installed MonoLisa fonts

Remove the installed files belonging to all previous MonoLisa
font families and variants, including:

- Original MonoLisa fonts from versions 1 and 2.
- MonoLisa Code.
- MonoLisa Text.
- Static font variants.
- Variable font variants.
- Locally patched MonoLisa font variants.

Using the installed file paths identified in the previous step,
navigate to the corresponding directories in COSMIC Files.

Hidden directories can be displayed using Ctrl+H.

Delete only the identified MonoLisa font files.

Alternatively, the identified files may be removed using
the appropriate terminal commands.

If the fonts reside inside a dedicated directory containing
only MonoLisa fonts, that directory may also be removed.

Administrator privileges may be necessary to remove manually
installed system-wide fonts.

If fonts were installed through a package manager, uninstall
the corresponding package instead of manually deleting its files.

Do not remove unrelated fonts or entire system font directories.

Do not remove the downloaded replacement fonts from the
dotfiles-of-theseus repository.

### 5. Refresh the font cache and verify removal

Refresh the Fontconfig cache:

```zsh
fc-cache -f
```

Verify that no previous MonoLisa fonts remain visible:

```zsh
fc-list --format '%{family}\t%{file}\n' | grep -i monolisa
```

Expected result: no output.

If any MonoLisa fonts remain, inspect their paths and remove
the corresponding previous installations.

If system-wide font files were removed and their caches require
rebuilding, run:

```zsh
sudo fc-cache -f
```

Do not proceed until the previous MonoLisa installations have
been removed.

These checks cover fonts visible to the current user, including
system-wide fonts. Other user accounts may have independent
per-user font installations.

### 6. Install the replacement fonts

Open the selected release directory in COSMIC Files.

For example, using v3.001:

```text
~/dotfiles-of-theseus/external-resources/monolisa/v3.001/
```

The following four variable TrueType font files must be installed:

```text
MonoLisaCode/ttf/MonoLisaCodeUpright.ttf
MonoLisaCode/ttf/MonoLisaCodeItalic.ttf
MonoLisaText/ttf/MonoLisaTextUpright.ttf
MonoLisaText/ttf/MonoLisaTextItalic.ttf
```

For each font file:

1. Double-click the font file to open it in the Fonts application.
2. Review the font preview.
3. Click Install.
4. Confirm that the font was installed.

The Fonts application manages the installation of the font
files into the native per-user font directory.

No manual directory creation, copying, symbolic links, or
administrator privileges are necessary.

If the font file does not open in the Fonts application,
use the file manager's Open With option to select Fonts.

#### Font viewer availability

Check whether GNOME Font Viewer is installed:

```zsh
command -v gnome-font-viewer
```

```zsh
apt-cache policy gnome-font-viewer
```

If the application is not already installed:

```zsh
sudo apt install gnome-font-viewer
```

The package is available through the standard repositories:

https://packages.ubuntu.com/noble/gnome-font-viewer

Installing GNOME Font Viewer does not require switching
from COSMIC to the GNOME desktop environment.

#### Known font installation UI issue

A reported Pop!\_OS 24.04 issue may cause the font viewer
to continue displaying Installing even after the font
has successfully installed.

https://github.com/pop-os/pop/issues/3896

If this occurs, close and reopen the font viewer and use
the Fontconfig verification commands below to confirm
whether the installation succeeded.

Do not repeatedly install the same font without first
checking whether it is already installed.

#### Alternative: Manual font installation

If graphical installation is unavailable or undesirable,
the four TrueType font files may instead be copied directly
into the native per-user font directory.

System76 documents this installation location:

https://github.com/pop-os/fonts#installation

For example, using v3.001:

```zsh
mkdir --parents "$HOME/.local/share/fonts/MonoLisa"
```

```zsh
cp -- "$HOME/dotfiles-of-theseus/external-resources/monolisa/v3.001/MonoLisaCode/ttf/"*.ttf "$HOME/.local/share/fonts/MonoLisa/"
```

```zsh
cp -- "$HOME/dotfiles-of-theseus/external-resources/monolisa/v3.001/MonoLisaText/ttf/"*.ttf "$HOME/.local/share/fonts/MonoLisa/"
```

Refresh the Fontconfig cache:

```zsh
fc-cache -f
```

Use either graphical installation or manual installation,
not both.

### 7. Verify the replacement fonts

List the installed MonoLisa font families, version metadata,
and file paths:

```zsh
fc-list --format '%{family}\t%{fontversion}\t%{file}\n' | grep -i monolisa | sort -u
```

Example verified output for v3.001:

```text
MonoLisaCode    196674    /home/nico/.local/share/fonts/MonoLisaCodeItalic.ttf
MonoLisaCode    196674    /home/nico/.local/share/fonts/MonoLisaCodeUpright.ttf
MonoLisaText    196674    /home/nico/.local/share/fonts/MonoLisaTextItalic.ttf
MonoLisaText    196674    /home/nico/.local/share/fonts/MonoLisaTextUpright.ttf
```

Confirm that:

- Both MonoLisaCode and MonoLisaText are available.
- All four variable font files are present.
- The installed fonts report the expected version metadata.
- No previous or duplicate MonoLisa installations remain.

Fontconfig reports fontversion as an encoded integer rather
than displaying the human-readable upstream release version.

Variable fonts may produce multiple Fontconfig entries for
different styles and weights within a single font file.
This is normal and does not indicate duplicate installations.

Graphical installation was verified on Pop!\_OS 24.04 LTS
with COSMIC. The font installer automatically placed all
four font files directly inside:

    ~/.local/share/fonts/

No manual directory creation or copying was necessary.

If the newly installed fonts are not visible, refresh
the Fontconfig cache and repeat the verification:

```zsh
fc-cache -f
```

#### Optional: Verify exact font file integrity

SHA-256 checksum verification provides additional confirmation
that the installed fonts are byte-for-byte identical to the
selected downloaded release.

This is particularly useful when upgrading between releases
that use identical font filenames.

For example, using v3.001, calculate the checksums of the
downloaded font files:

```zsh
sha256sum "$HOME/dotfiles-of-theseus/external-resources/monolisa/v3.001/MonoLisaCode/ttf/"*.ttf "$HOME/dotfiles-of-theseus/external-resources/monolisa/v3.001/MonoLisaText/ttf/"*.ttf
```

Calculate the checksums of the installed font files using
the actual installed paths reported by Fontconfig:

```zsh
fc-list --format '%{family}\t%{file}\n' | grep -i monolisa | cut -f2 | sort -u | while IFS= read -r font; do sha256sum -- "$font"; done
```

The checksum for each corresponding font file must match.

Completely restart applications using MonoLisa after
installation.

## Windows - PowerShell

### Official documentation

Follow the native Windows font installation and removal
procedures documented by Microsoft:

https://support.microsoft.com/en-us/windows/experience/personalization/manage-fonts-in-windows

### 3. Identify previously installed MonoLisa fonts

Open Windows Fonts settings:

```powershell
Start-Process 'ms-settings:fonts'
```

Alternatively, navigate to:

Settings > Personalization > Fonts

Search for MonoLisa under Available fonts.

Inspect the current-user font installation directory:

```powershell
Get-ChildItem -LiteralPath "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" -Filter '*MonoLisa*' -File -ErrorAction SilentlyContinue
```

Inspect the system-wide font installation directory:

```powershell
Get-ChildItem -LiteralPath "$env:WINDIR\Fonts" -Filter '*MonoLisa*' -File
```

Inspect the current-user font registrations:

```powershell
reg.exe query "HKCU\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" /f MonoLisa
```

Inspect the system-wide font registrations:

```powershell
reg.exe query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" /f MonoLisa
```

These commands are for inspection only and do not modify
installed fonts or registry entries.

### 4. Uninstall all previously installed MonoLisa fonts

Navigate to:

Settings > Personalization > Fonts

Search for MonoLisa.

For each previously installed MonoLisa font family or face,
open its options and select Uninstall.

Remove all previously installed MonoLisa variants, including:

- Original MonoLisa fonts from versions 1 and 2.
- MonoLisa Code.
- MonoLisa Text.
- Static font variants.
- Variable font variants.
- Locally patched MonoLisa font variants.

Administrator privileges may be required to uninstall fonts
previously installed for all users.

If necessary, inspect the classic Windows Fonts interface:

```powershell
explorer.exe shell:Fonts
```

Use Windows' native font management interfaces to uninstall
fonts.

Do not manually delete font files or registry entries as a
substitute for native font uninstallation.

If an application prevents font removal, close the application
and retry.

Restart Windows if necessary to release remaining font handles
or resolve stale font information.

### 5. Verify removal of the previous fonts

Search for MonoLisa again in Windows Fonts settings.

Repeat the filesystem inspection commands:

```powershell
Get-ChildItem -LiteralPath "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" -Filter '*MonoLisa*' -File -ErrorAction SilentlyContinue
```

```powershell
Get-ChildItem -LiteralPath "$env:WINDIR\Fonts" -Filter '*MonoLisa*' -File
```

Repeat the registry inspection commands:

```powershell
reg.exe query "HKCU\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" /f MonoLisa
```

```powershell
reg.exe query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" /f MonoLisa
```

Expected results:

- No MonoLisa fonts listed in Windows Fonts settings.
- No matching installed MonoLisa font files.
- No matching MonoLisa font registry entries.

The registry search commands should report zero matching results
when no MonoLisa registrations remain.

If any previous installations remain, investigate before
installing the replacement fonts.

These checks cover the current user and system-wide font
installations. Other Windows user accounts may have independent
per-user font installations.

### 6. Install the replacement fonts

Open the selected release directory in Windows File Explorer.

For example, using v3.001:

```powershell
explorer.exe "$HOME\dotfiles-of-theseus\external-resources\monolisa\v3.001"
```

The following four variable TrueType font files must be installed:

```text
MonoLisaCode/ttf/MonoLisaCodeUpright.ttf
MonoLisaCode/ttf/MonoLisaCodeItalic.ttf
MonoLisaText/ttf/MonoLisaTextUpright.ttf
MonoLisaText/ttf/MonoLisaTextItalic.ttf
```

For each font file:

1. Right-click the font file.
2. Select Install.

Use Show more options if necessary.

The standard installation procedure uses the Install option
rather than Install for all users.

Do not install the same font files using both methods.

Windows manages the installed font copies and corresponding
font registrations.

The installed current-user font files are normally located in:

```text
%LOCALAPPDATA%\Microsoft\Windows\Fonts\
```

Do not manually copy font files into Windows font directories
or create symbolic links as a substitute for native installation.

### 7. Verify the replacement fonts

Open Windows Fonts settings:

```powershell
Start-Process 'ms-settings:fonts'
```

Search for MonoLisa.

Verify that both MonoLisa Code and MonoLisa Text are available,
including their upright and italic variants.

Inspect the installed current-user font files:

```powershell
Get-ChildItem -LiteralPath "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" -Filter '*MonoLisa*' -File
```

Inspect the current-user font registrations:

```powershell
reg.exe query "HKCU\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" /f MonoLisa
```

Verify that no unintended system-wide duplicates exist:

```powershell
Get-ChildItem -LiteralPath "$env:WINDIR\Fonts" -Filter '*MonoLisa*' -File
```

```powershell
reg.exe query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" /f MonoLisa
```

For the standard current-user installation, no system-wide
MonoLisa duplicates should be present.

#### Verify font version and file integrity

Inspect the installed font version information through Windows
font properties where available.

To confirm that the installed files exactly match the selected
release, calculate SHA-256 checksums of the downloaded fonts:

```powershell
Get-ChildItem -LiteralPath "$HOME\dotfiles-of-theseus\external-resources\monolisa\v3.001\MonoLisaCode\ttf", "$HOME\dotfiles-of-theseus\external-resources\monolisa\v3.001\MonoLisaText\ttf" -Filter '*.ttf' -File | Get-FileHash -Algorithm SHA256
```

Calculate SHA-256 checksums of the installed fonts:

```powershell
Get-ChildItem -LiteralPath "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" -Filter '*MonoLisa*.ttf' -File | Get-FileHash -Algorithm SHA256
```

The checksum for each corresponding font file must match.

Windows may assign a different installed filename. Compare the
corresponding font files rather than relying solely on their
filenames.

## Application configuration and verification

### 8. Review font family names

An upstream release may change the internal font family names
or available OpenType features.

For example, MonoLisa version 3 renamed the original MonoLisa
font family to MonoLisaCode and introduced MonoLisaText.

Official version 2 to version 3 migration documentation:

https://www.monolisa.dev/releases/3.000

Review the actual installed font family names before changing
application configurations.

The font filenames are not necessarily identical to the
font family names recognized by applications.

Review the following Git-managed configurations if necessary:

- [WezTerm](../../environments/shared/wezterm.lua)
- [Visual Studio Code](../../environments/shared/vscode.settings.jsonc)

Use MonoLisa Code for terminal and source code display.

Use MonoLisa Text where proportional text display is intended.

Retain the existing Nerd Font symbol fallbacks where appropriate.

Review any configured OpenType features when upgrading between
releases that change ligatures, stylistic sets, or character
variants.

If font family names change, coordinate updates to the shared
configurations with installation on both operating systems.

Otherwise, applications on a workstation still using the
previous release may temporarily use fallback fonts.

### 9. Restart and verify applications

Completely restart WezTerm and Visual Studio Code after
installing the replacement fonts.

Verify that both applications recognize and use the intended
font family without unexpected fallback behavior.

WezTerm provides the following font inspection commands:

```text
wezterm ls-fonts
```

```text
wezterm ls-fonts --list-system
```

Official WezTerm font documentation:

https://wezterm.org/config/fonts.html

Verify that the intended font weights, upright and italic
variants, and configured OpenType features render correctly.

If applications continue to recognize outdated font information,
log out and log back in or restart the operating system.

## Completing the installation or upgrade

### 10. Update the installation ledger

Open the selected release's version-specific README.md.

Record the installation date for the corresponding operating
system only after confirming that all three steps were completed:

1. All previously installed MonoLisa fonts were uninstalled.
2. MonoLisa Code was installed and verified.
3. MonoLisa Text was installed and verified.

The selected release must be the sole installed version of
both font families upon completion.

Use the date format:

```text
YYYY-MMM-D
```

Examples:

```text
2026-Nov-10
2027-Jan-7
```

Leave the other operating system's installation date unchanged
until its installation procedure has been completed.

### 11. Remove the previous release

Once the replacement fonts have been installed and verified,
the previously downloaded ZIP archives and extracted
distributions may be removed from that workstation.

The installed fonts are independent copies and do not depend
on the downloaded source distributions.

Retain the previous version's installation ledger until both
operating systems have been upgraded.

Once both environments have been upgraded, remove the previous
version directory from the repository.

Only one fully deployed release should normally remain in
the working tree.

Previously committed installation ledgers remain recoverable
from Git history.

The commercially licensed font files themselves are not
recoverable from Git history because they are never tracked.

### 12. Verify Git tracking

From the repository root:

```text
git ls-files -- external-resources/monolisa/
```

For example, with v3.001 as the sole tracked release:

```text
external-resources/monolisa/.gitignore
external-resources/monolisa/README.md
external-resources/monolisa/v3.001/README.md
```

No downloaded ZIP archives, extracted distributions, font files,
or accompanying upstream documentation should appear.

Review the repository status:

```text
git status --short
```

After staging the intended documentation changes, verify
the staged files:

```text
git diff --cached --name-status
```

Do not force-add ignored MonoLisa distribution files.

Do not use Git's ignored-file cleanup options against this
directory unless intentionally deleting the locally retained
licensed distributions.

Review the changes, commit them, and push them to the remote
repository.

## Synchronizing upgrades across workstations

Git synchronizes the installation documentation and
version-specific installation ledgers.

It does not download, install, uninstall, or remove fonts.

Pulling a commit that removes an older installation ledger
does not necessarily remove the ignored ZIP archives and
extracted fonts from the local filesystem.

Each workstation must independently complete the applicable
font installation and verification procedure.

## Technical references

### MonoLisa

- https://www.monolisa.dev/faq#how-to-install-the-typeface
- https://www.monolisa.dev/faq#how-can-i-figure-out-which-version-of-the-typeface-i-have-installed
- https://www.monolisa.dev/releases
- https://www.monolisa.dev/releases/3.000

### Pop!\_OS and Linux font management

- https://github.com/pop-os/fonts#installation
- https://wiki.debian.org/Fonts
- https://fontconfig.pages.freedesktop.org/fontconfig/fontconfig-user.html
- https://manpages.debian.org/bookworm/fontconfig/fc-cache.1.en.html
- https://manpages.debian.org/testing/fontconfig/fc-list.1.en.html
- https://manpages.debian.org/bookworm/fontconfig/fc-scan.1.en.html

The locally installed Fontconfig manual pages can also be accessed
using:

```zsh
man fc-list
```

```zsh
man fc-cache
```

```zsh
man fc-scan
```

### Windows font management

- https://support.microsoft.com/en-us/windows/experience/personalization/manage-fonts-in-windows
- https://learn.microsoft.com/en-us/windows/win32/gdi/font-installation-and-deletion

### WezTerm font configuration

- https://wezterm.org/config/fonts.html

### Git ignore rules

- https://git-scm.com/docs/gitignore

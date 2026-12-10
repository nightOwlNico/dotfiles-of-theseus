# dotfiles-of-theseus (DOT)

An ever-evolving development environment, one dotfile at a time

## Initial Setup

Complete the following steps using the operating system's preinstalled
terminal and shell. Once WezTerm is installed and configured, use it
for the remainder of the development environment setup.

### Starting Environment

#### Pop!\_OS - Bash

Open the preinstalled Terminal application.

#### Windows - PowerShell

Open Windows Terminal from the Start menu and select the Windows
PowerShell profile.

<!--
Windows Terminal is a terminal emulator.
Windows PowerShell (powershell.exe) is the preinstalled shell.
PowerShell 7 (pwsh.exe) will be installed later.
WezTerm will eventually replace Windows Terminal as the preferred
terminal emulator.
-->

### Google Chrome

#### Pop!\_OS - Bash

Download the appropriate `.deb` package from
[Google Chrome](https://www.google.com/chrome/) using the preinstalled
web browser and install it.

#### Windows - PowerShell

```powershell
winget install --id Google.Chrome --exact --source winget
```

Sign in to Google Chrome and restore access to GitHub.

### Git

#### Verify Installation

```shell
git --version
```

If Git is not already installed, install it using the appropriate
command below.

#### Pop!\_OS - Bash

```bash
sudo apt update
```

```bash
sudo apt install git
```

#### Windows - PowerShell

```powershell
winget install --id Git.Git --exact --source winget
```

Close and reopen Windows Terminal after installing Git to refresh
the PATH environment variable.

#### Configuration

```shell
git config --global user.name "nightOwlNico"
```

Find the GitHub-provided no-reply email address in
[GitHub Settings - Emails](https://github.com/settings/emails).

```shell
git config --global user.email "77067922+nightOwlNico@users.noreply.github.com"
```

<!--
Official Git installation documentation:
https://git-scm.com/install/

GitHub commit email documentation:
https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address
-->

### GitHub SSH

<!--
Official GitHub SSH documentation:
https://docs.github.com/en/authentication/connecting-to-github-with-ssh/checking-for-existing-ssh-keys
https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent
https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account
https://docs.github.com/en/authentication/connecting-to-github-with-ssh/testing-your-ssh-connection

Generate a separate SSH key for each machine.
Never commit, share, or upload the private SSH key.
Only the public key (the file ending in .pub) should be added to GitHub.
-->

#### Verify OpenSSH Installation

```shell
ssh -V
```

If OpenSSH is not installed, install the OpenSSH client.

##### Pop!\_OS - Bash

```bash
sudo apt install openssh-client
```

##### Windows - PowerShell

Run from an elevated PowerShell session if required.

```powershell
Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
```

#### Check for Existing SSH Keys

##### Pop!\_OS - Bash

```bash
ls -la "$HOME/.ssh"
```

##### Windows - PowerShell

```powershell
Get-ChildItem -Path "$HOME\.ssh" -Force
```

On a fresh machine, the `.ssh` directory may not exist yet.

#### Generate SSH Key

If an appropriate SSH key does not already exist, generate a new
Ed25519 SSH key.

```shell
ssh-keygen -t ed25519 -C "77067922+nightOwlNico@users.noreply.github.com"
```

Accept the default file location and enter a secure passphrase.
Do not overwrite an existing SSH key.

<!--
Default private key:
    ~/.ssh/id_ed25519

Default public key:
    ~/.ssh/id_ed25519.pub

The email address passed to ssh-keygen is a comment identifying the key.
It does not determine which GitHub account the key authenticates with.
-->

#### Add SSH Key to GitHub

##### Pop!\_OS - Bash

Display the public key and copy its contents.

```bash
cat "$HOME/.ssh/id_ed25519.pub"
```

##### Windows - PowerShell

Copy the public key directly to the clipboard.

```powershell
Get-Content -Path "$HOME\.ssh\id_ed25519.pub" -Raw | Set-Clipboard
```

Open [GitHub Settings - SSH and GPG Keys](https://github.com/settings/keys).

Select **New SSH key**, enter a title identifying the machine, select
**Authentication Key**, paste the public key, and select **Add SSH key**.

#### Verify SSH Connection

```shell
ssh -T git@github.com
```

If prompted to trust GitHub's SSH host key, verify its fingerprint
against the
[official GitHub SSH key fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints)
before accepting it.

A successful response confirms authentication and explains that GitHub
does not provide shell access.

<!--
GitHub's SSH authentication test can return exit code 1 even when
authentication succeeds.

For optional SSH agent configuration, refer to:
https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent

An SSH agent is convenient for caching the key's passphrase, but is
not required for cloning the repository.
-->

### Clone dotfiles-of-theseus

Clone `dotfiles-of-theseus` directly into the home directory
(`~/dotfiles-of-theseus`).

#### Pop!\_OS - Bash

```bash
git clone git@github.com:nightOwlNico/dotfiles-of-theseus.git "$HOME/dotfiles-of-theseus"
```

#### Windows - PowerShell

```powershell
git clone git@github.com:nightOwlNico/dotfiles-of-theseus.git "$HOME\dotfiles-of-theseus"
```

<!--
The repository must be cloned directly into the home directory.

All configuration symlinking commands intentionally reference this
fixed repository location rather than the current working directory.
-->

### Shell

#### Pop!\_OS - Zsh

Install Zsh.

```bash
sudo apt update
```

```bash
sudo apt install zsh
```

Set Zsh as the default login shell.

```bash
chsh --shell "$(command -v zsh)"
```

Log out of Pop!\_OS and log back in to apply the login shell change.

Reopen the preinstalled Terminal application and verify Zsh.

```zsh
zsh --version
```

<!--
Zsh documentation:
https://zsh.sourceforge.io/

WezTerm uses the user's login shell on Unix-like operating systems
unless config.default_prog specifies another program.
-->

#### Windows - PowerShell

Install PowerShell 7.

```powershell
winget install --id Microsoft.PowerShell --exact --source winget
```

Close and reopen Windows Terminal, then select the newly installed
PowerShell profile rather than Windows PowerShell.

Verify the PowerShell version.

```powershell
$PSVersionTable.PSVersion
```

<!--
Official PowerShell installation documentation:
https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows

Windows PowerShell 5.1:
    powershell.exe

PowerShell 7:
    pwsh.exe

PowerShell 7 installs alongside Windows PowerShell 5.1 rather than
replacing it.

The WezTerm configuration explicitly uses pwsh.exe.
-->

#### Developer Mode

Enable Windows Developer Mode to allow the creation of symbolic links
from non-elevated PowerShell 7 sessions.

```powershell
Start-Process "ms-settings:developers"
```

<!--
Windows PowerShell 5.1 does not support unprivileged symbolic link
creation through Developer Mode. PowerShell 7 does.

Official documentation:
https://learn.microsoft.com/en-us/windows/advanced-settings/developer-mode

PowerShell symbolic link documentation:
https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/new-item

Relevant PowerShell issue:
https://github.com/PowerShell/PowerShell/issues/7967
-->

### WezTerm

<!--
WezTerm is the last application installed during Initial Setup.

Install and configure WezTerm using the operating system's preinstalled
terminal emulator before launching WezTerm for the first time.

Default shell behavior:
https://wezterm.org/config/launch.html

On Windows, WezTerm defaults to cmd.exe through COMSPEC when no custom
configuration is loaded. The shared configuration overrides this behavior
using config.default_prog to launch PowerShell 7 (pwsh.exe).

On Pop!_OS, WezTerm uses the user's login shell by default.

Do not modify COMSPEC to change WezTerm's default shell.
-->

#### Installation

##### Pop!\_OS - Zsh

<!--
Official WezTerm Linux installation documentation:
https://wezterm.org/install/linux.html#using-the-apt-repo

The APT repository must be configured before installing WezTerm.

The stable and nightly packages cannot be installed simultaneously.
For the stable release, install wezterm instead of wezterm-nightly,
provided the stable package supports the installed Pop!_OS version.
-->

Install the prerequisites for configuring the APT repository.

```zsh
sudo apt install curl gpg
```

Add the WezTerm repository signing key.

```zsh
curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
```

Add the WezTerm APT repository.

```zsh
printf '%s\n' 'Types: deb' 'URIs: https://apt.fury.io/wez/' 'Suites: *' 'Components: *' 'Signed-By: /usr/share/keyrings/wezterm-fury.gpg' | sudo tee /etc/apt/sources.list.d/wezterm.sources
```

Set the repository signing key permissions.

```zsh
sudo chmod 644 /usr/share/keyrings/wezterm-fury.gpg
```

Update the package index.

```zsh
sudo apt update
```

Install WezTerm Nightly.

```zsh
sudo apt install wezterm-nightly
```

##### Windows - PowerShell

<!--
Official WezTerm Windows installation documentation:
https://wezterm.org/install/windows.html

Nightly releases:
https://github.com/wezterm/wezterm/releases/tag/nightly

For the stable release, use the package ID wez.wezterm instead
of wez.wezterm.nightly.

If WinGet reports an installer hash mismatch for the nightly package,
do not bypass the hash verification. Use the official nightly installer
or retry after the WinGet package manifest has been updated.
-->

```powershell
winget install --id wez.wezterm.nightly --exact --source winget
```

#### Symlinking

##### Prerequisites

- Clone `dotfiles-of-theseus` directly into your home directory (`~/dotfiles-of-theseus`).
- Ensure the source configuration files exist before creating symbolic links.
- Back up or remove any existing destination files before creating symbolic links.
- On Windows, use PowerShell 7 with Developer Mode enabled or run PowerShell as Administrator.
- Windows PowerShell 5.1 requires elevation to create symbolic links, even when Developer Mode is enabled.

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

##### Pop!\_OS - Zsh

```zsh
ln --symbolic --no-target-directory "$HOME/dotfiles-of-theseus/environments/shared/wezterm.lua" "$HOME/.wezterm.lua"
```

##### Windows - PowerShell

```powershell
New-Item -ItemType SymbolicLink -Path "$HOME\.wezterm.lua" -Target "$HOME\dotfiles-of-theseus\environments\shared\wezterm.lua"
```

#### Launch

Close the preinstalled terminal emulator and launch WezTerm.

Verify that WezTerm opens using the preferred shell for the environment:

- Pop!\_OS: Zsh
- Windows: PowerShell 7

<!--
The shared WezTerm configuration must support the selected environment
before launching WezTerm.

To verify which configuration file WezTerm loaded, open the debug
overlay with Ctrl+Shift+L and evaluate:

    wezterm.config_file

To launch WezTerm without loading its configuration:

Pop!_OS:
    wezterm --skip-config start -- zsh

Windows:
    wezterm --skip-config start -- pwsh.exe -NoLogo

This is useful if the shared configuration prevents WezTerm from
starting correctly.
-->

## Development Environment Setup

Complete all remaining installation and configuration steps from within
WezTerm using the preferred shell for the environment.

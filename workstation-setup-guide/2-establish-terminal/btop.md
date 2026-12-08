# btop

https://github.com/aristocratos/btop
https://github.com/aristocratos/btop4win

## Installation

### Pop!\_OS - Zsh

https://github.com/aristocratos/btop#installation

```zsh
sudo apt install btop
```

### Windows - PowerShell

https://github.com/aristocratos/btop4win/releases/latest

Download the `btop4win-LHM-x64.zip` asset from the latest release.

Extract the archive so that the executable is located at:

```text
D:\dev\btop4win-LHM-x64\btop4win\btop4win.exe
```

Ensure the latest Microsoft Visual C++ x64 Redistributable is installed:
https://aka.ms/vs/17/release/vc_redist.x64.exe

<!--
btop4win is distributed in two variants:

    btop4win
    btop4win-LHM

The LHM variant was selected because it uses LibreHardwareMonitor
to provide additional hardware monitoring capabilities, including
GPU monitoring, CPU temperature monitoring, and more accurate
CPU clock monitoring.

The required LibreHardwareMonitor DLLs are included in the archive.
Keep the extracted application files together.

Unlike the standard variant, btop4win-LHM requires Administrator
privileges to run.

Official release documentation:
https://github.com/aristocratos/btop4win/releases/latest

LibreHardwareMonitor:
https://github.com/LibreHardwareMonitor/LibreHardwareMonitor

LHM C++ integration:
https://github.com/aristocratos/LHM-CppExport

The installation directory must match the btop_dir variable in the
Git-managed WezTerm configuration:

    ~/dotfiles-of-theseus/environments/shared/wezterm.lua

WezTerm automatically launches btop4win-LHM in its first tab using
Windows Sudo to obtain the required Administrator privileges.
-->

## Launching

### Pop!\_OS - Zsh

```zsh
btop
```

### Windows - PowerShell

```powershell
sudo "D:\dev\btop4win-LHM-x64\btop4win\btop4win.exe"
```

<!--
Windows Sudo must be enabled to use the above command.

Official Windows Sudo documentation:
https://learn.microsoft.com/en-us/windows/sudo/
-->

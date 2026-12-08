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

The version-pinned btop4win-LHM distribution is included in the
dotfiles-of-theseus repository under:

[Subprojects - btop4win-LHM](../../subprojects/btop4win-LHM-latest-release-location/)

No separate download or extraction is necessary when setting up a
new workstation from the repository.

Ensure the latest Microsoft Visual C++ x64 Redistributable is installed:
https://aka.ms/vs/17/release/vc_redist.x64.exe

Ensure Windows Sudo is enabled and configured in Inline mode:
https://learn.microsoft.com/en-us/windows/advanced-settings/sudo/

> [!NOTE]
> To upgrade to a newer btop4win-LHM release, follow the
> [release upgrade procedure](../../subprojects/btop4win-LHM-latest-release-location/README.md).
> Do not simply replace the distribution or change its executable path,
> as the previous Windows kernel driver may still be loaded.

<!--
btop4win is distributed in two variants:

    btop4win
    btop4win-LHM

The LHM variant was selected because it uses LibreHardwareMonitor
to provide additional hardware monitoring capabilities, including
GPU monitoring, CPU temperature monitoring, and more accurate
CPU clock monitoring.

The required LibreHardwareMonitor DLLs are included in the
distribution. Keep the extracted application files together.

Unlike the standard variant, btop4win-LHM requires Administrator
privileges to run with full hardware monitoring capabilities.

Official release documentation:
https://github.com/aristocratos/btop4win/releases

LibreHardwareMonitor:
https://github.com/LibreHardwareMonitor/LibreHardwareMonitor

LHM C++ integration:
https://github.com/aristocratos/LHM-CppExport

The active release and its installation directory are specified
by the btop_dir variable in the Git-managed WezTerm configuration:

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

WezTerm automatically launches btop4win-LHM using the release
specified in its Git-managed configuration:

[wezterm.lua](../../environments/shared/wezterm.lua)

To launch btop4win-LHM manually, navigate to the active release's
extracted `btop4win` directory and run:

```powershell
sudo.exe .\btop4win.exe
```

<!--
Windows Sudo must be enabled to use the above command.

Official Windows Sudo documentation:
https://learn.microsoft.com/en-us/windows/advanced-settings/sudo/
-->

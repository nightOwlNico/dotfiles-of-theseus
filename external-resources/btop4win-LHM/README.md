# btop4win-LHM Latest Release Location

This directory is the designated location for downloading, extracting,
maintaining, and versioning the btop4win-LHM distribution used by
dotfiles-of-theseus on Windows.

The LHM variant provides additional hardware monitoring capabilities
through LibreHardwareMonitor and requires administrator privileges.

## Upstream resources

- Releases: https://github.com/aristocratos/btop4win/releases
- Repository: https://github.com/aristocratos/btop4win
- LibreHardwareMonitor: https://github.com/LibreHardwareMonitor/LibreHardwareMonitor

## Directory conventions

Each release must be placed inside a directory named exactly after its
upstream GitHub release tag (e.g., `v1.0.5`).

Preserve the original downloaded ZIP filename and extracted directory name.

Example:

```text
btop4win-LHM-latest-release-location/
├── .gitignore
├── README.md
└── v1.0.5/
    ├── btop4win-LHM-x64.zip
    └── btop4win-LHM-x64/
        └── btop4win/
            ├── btop4win.exe
            ├── btop.conf
            ├── LibreHardwareMonitorLib.dll
            └── ...
```

Both the original ZIP archive and the extracted distribution are
intentionally committed to Git.

The original ZIP preserves the upstream distribution exactly as downloaded,
while the extracted distribution is used directly by WezTerm.

Only one verified release should normally be retained in the working tree.
Previous releases are preserved in Git history.

## Upgrading to a new release

> [!WARNING]
> Do not simply download a new release and change the executable path
> in wezterm.lua.
>
> btop4win-LHM uses a Windows kernel driver that can remain loaded and
> registered even after the btop4win application has exited.
>
> The R0btop4win service name is not version-specific. A newer release
> may attempt to reuse a driver belonging to a previous release.
>
> Follow the cleanup and verification procedure below before launching
> a different release or relocating an existing distribution.

### 1. Download and extract the new release

Visit:

https://github.com/aristocratos/btop4win/releases

1. Review the release notes and any changes to hardware monitoring,
   driver requirements, or configuration options.
2. Create a new directory inside this directory, named exactly after
   the desired release tag (e.g., `v1.0.6`).
3. Download the `btop4win-LHM-x64.zip` release asset into that directory.
4. Preserve the original ZIP filename.
5. Use Windows Explorer's "Extract All..." functionality to extract
   the ZIP into a `btop4win-LHM-x64` directory alongside the ZIP.
6. Confirm that the extracted distribution contains `btop4win.exe`.
7. Retain the previous release until the new release has been verified.

Do not launch the new executable yet.

If the upstream distribution structure or asset name changes, adjust
these instructions and the WezTerm configuration accordingly.

Download only from trusted upstream release sources. Verify published
checksums or signatures when available.

### 2. Temporarily disable btop4win-LHM startup

Open:

[environments/shared/wezterm.lua](../../environments/shared/wezterm.lua)

Locate:

```lua
local enable_windows_btop_startup = true
```

Temporarily change it to:

```lua
local enable_windows_btop_startup = false
```

Save the file.

This disables the custom btop4win-LHM startup layout while preserving
WezTerm's normal default program and working directory.

Do not commit this temporary change.

### 3. Quit all running btop4win instances

Gracefully quit btop4win in every WezTerm window.

Close all corresponding terminal tabs, including any additional
Administrator WezTerm windows.

The PowerShell process that launched btop4win may remain open because
of the `-NoExit` argument in wezterm.lua.

Its working directory may also prevent Windows from deleting or
relocating the previous distribution.

Completely quit all WezTerm instances when performing the upgrade.

Open PowerShell as Administrator directly from the Windows Start menu
for the following cleanup steps.

### 4. Check for running processes

Run:

```powershell
Get-Process -Name 'btop4win*' -ErrorAction SilentlyContinue
```

Expected result: no output.

If any processes remain, identify and close them before proceeding.

To inspect their executable paths:

```powershell
Get-Process -Name 'btop4win*' | Format-List Id, ProcessName, Path
```

Run the path inspection command as Administrator because elevated
processes may not expose their executable paths to non-elevated shells.

### 5. Inspect registered kernel drivers

Run:

```powershell
Get-CimInstance Win32_SystemDriver | Where-Object { $_.Name -match 'btop' -or $_.PathName -match 'btop4win' } | Format-List Name, State, Started, StartMode, PathName
```

A previous installation may have left behind a driver resembling:

```text
Name      : R0btop4win
State     : Running
Started   : True
StartMode : Manual
PathName  : \??\C:\Users\...\btop4win\btop4win.sys
```

Inspect the specific known service:

```powershell
sc.exe query R0btop4win
```

If the service does not exist and error 1060 is returned, proceed to
the verification step.

If the service exists, confirm that it belongs to btop4win before
performing the following cleanup.

### 6. Stop and unregister the previous kernel driver

From elevated PowerShell, if the driver is still running:

```powershell
sc.exe stop R0btop4win
```

Expected successful state:

```text
STATE : 1 STOPPED
```

Once stopped, remove its service registration if it still exists:

```powershell
sc.exe delete R0btop4win
```

Expected result:

```text
[SC] DeleteService SUCCESS
```

If the driver cannot be stopped or Windows marks the service for
deletion without immediately removing it, do not launch the new release.

If the driver belongs to btop4win, request deletion of its service
registration and restart Windows before continuing.

If a future release uses a different driver or service name, review
its upstream documentation before performing manual driver cleanup.

Do not indiscriminately remove other hardware monitoring drivers.

### 7. Verify that the previous driver has been removed

Run:

```powershell
sc.exe query R0btop4win
```

Expected result:

```text
FAILED 1060:
The specified service does not exist as an installed service.
```

Error 1060 is the desired result in this context.

Also verify that the service registry entry no longer exists:

```powershell
Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Services\R0btop4win'
```

Expected result:

```text
False
```

Deleting the service registration does not necessarily remove the
generated .sys file from disk. It removes the Windows service
registration associated with that file.

### 8. Restart Windows

A Windows restart is recommended for this upgrade procedure, even
when the previous kernel driver appears to have been successfully
stopped and unregistered.

This provides a clean baseline and helps release any remaining file
or directory handles.

Ensure that `enable_windows_btop_startup` is still set to `false`.

Save any unrelated work and restart Windows:

```powershell
Restart-Computer
```

Use Restart rather than Shut down.

Do not enable btop4win-LHM startup yet.

### 9. Verify a clean system after restarting

Run the following commands individually:

```powershell
Get-Process -Name 'btop4win*' -ErrorAction SilentlyContinue
```

```powershell
Get-CimInstance Win32_SystemDriver | Where-Object { $_.Name -match 'btop' -or $_.PathName -match 'btop4win' } | Format-List Name, State, Started, StartMode, PathName
```

```powershell
sc.exe query R0btop4win
```

```powershell
Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Services\R0btop4win'
```

All four checks must pass before proceeding:

| Check                       | Expected result |
| --------------------------- | --------------- |
| Running btop4win processes  | No output       |
| Registered btop4win drivers | No output       |
| R0btop4win service query    | Error 1060      |
| R0btop4win registry entry   | False           |

If any of these checks fail, investigate before launching the new
release.

### 10. Review and migrate btop configuration

Review the previous release's `btop.conf` and compare it with the
configuration supplied by the new release.

Transfer any desired settings, themes, or other customizations.

Avoid blindly replacing the new configuration file with an older
configuration file because configuration options may have changed
between releases.

The original ZIP archive remains unchanged and provides a reference
copy of the upstream configuration.

### 11. Update the WezTerm executable location

Open:

[environments/shared/wezterm.lua](../../environments/shared/wezterm.lua)

Locate the `btop_dir` declaration.

For example:

```lua
local btop_dir = wezterm.home_dir .. "/dotfiles-of-theseus/subprojects/btop4win-LHM-latest-release-location/v1.0.5/btop4win-LHM-x64/btop4win"
```

Replace the version directory with the newly downloaded release tag.

The rest of the path should remain unchanged if the upstream
distribution structure has not changed.

Using `wezterm.home_dir` keeps the path portable across Windows
machines and user profiles.

Confirm that the new executable exists before enabling startup.

For example, using v1.0.5:

```powershell
Test-Path "$HOME\dotfiles-of-theseus\subprojects\btop4win-LHM-latest-release-location\v1.0.5\btop4win-LHM-x64\btop4win\btop4win.exe"
```

Replace the example version with the actual selected release.

Expected result:

```text
True
```

### 12. Re-enable btop4win-LHM startup

Change:

```lua
local enable_windows_btop_startup = false
```

Back to:

```lua
local enable_windows_btop_startup = true
```

Save wezterm.lua.

Completely quit WezTerm and relaunch it normally.

The expected startup layout is:

- Tab 1: Elevated btop4win-LHM from the newly selected release.
- Tab 2: Normal development PowerShell session.
- Tab 2 is focused automatically.

### 13. Verify the new executable and kernel driver paths

Open PowerShell as Administrator directly from the Windows Start menu.

Avoid opening another Administrator WezTerm instance because doing so
may trigger the custom startup layout and launch another btop4win
instance.

Verify the running executable:

```powershell
Get-Process -Name 'btop4win*' | Format-List Id, ProcessName, Path
```

Verify the registered kernel driver:

```powershell
Get-CimInstance Win32_SystemDriver -Filter "Name='R0btop4win'" | Format-List Name, State, Started, StartMode, PathName
```

Also check for any other btop4win-related driver registrations:

```powershell
Get-CimInstance Win32_SystemDriver | Where-Object { $_.Name -match 'btop' -or $_.PathName -match 'btop4win' } | Format-List Name, State, Started, StartMode, PathName
```

For releases using the current LibreHardwareMonitor driver architecture,
the expected results are:

- The btop4win.exe process is running.
- Its executable path references the selected version directory.
- R0btop4win is registered and running.
- Its driver path references the selected version directory.
- No btop4win process or driver references a previous release.

For example, using v1.0.5:

```text
Name      : R0btop4win
State     : Running
Started   : True
StartMode : Manual
PathName  : \??\C:\Users\...\btop4win-LHM-latest-release-location\v1.0.5\btop4win-LHM-x64\btop4win\btop4win.sys
```

The `\??\` prefix is normal Windows NT path syntax.

Also verify that the expected hardware monitoring functionality is
working inside btop4win.

If the driver is missing, blocked, or references an unexpected
location, investigate before considering the upgrade successful.

Future releases may use a different driver architecture, in which
case these expected results should be updated.

### 14. Remove the previous release

Only after verifying that the new release works correctly:

1. Confirm that no running processes or registered drivers reference
   the previous release.
2. Delete the entire previous version directory, including its ZIP
   archive and extracted distribution.
3. Retain the newly verified version directory.
4. Retain this README.md and the parent .gitignore.

If Windows refuses to delete the previous directory, check whether
a terminal, application, or kernel driver still references it.

An open PowerShell session whose current working directory is inside
the old distribution can prevent directory deletion.

Previous releases remain recoverable from Git history.

### 15. Review and commit the upgrade

From the repository root:

```powershell
git status --short
```

Expected changes may include:

- Addition of the new release ZIP archive.
- Addition of the new extracted distribution.
- Removal of the previous release directory.
- Updated btop_dir in wezterm.lua.
- Updated btop.conf settings, if applicable.
- Documentation changes, if applicable.

Do not commit runtime-generated driver or log files.

Ensure that `enable_windows_btop_startup` has been restored to `true`.

Review the changes, commit them, and push them to the remote
repository.

## Pulling a release upgrade on another Windows machine

Git synchronizes the release distribution and WezTerm configuration.
It does not synchronize Windows kernel driver registrations or
running processes.

Before pulling a commit that replaces or relocates btop4win-LHM:

1. Gracefully quit all btop4win instances.
2. Completely quit all WezTerm windows.
3. Open elevated PowerShell directly.
4. Stop and unregister any lingering btop4win kernel driver using
   the cleanup procedure above.
5. Verify that no btop4win processes or driver registrations remain.
6. Restart Windows if necessary.
7. Do not relaunch WezTerm until the upgrade has been pulled.
8. Check for local Git changes, especially changes to btop.conf.
9. Pull the repository using the standalone PowerShell session.
10. Confirm that wezterm.lua references the newly selected release.
11. Relaunch WezTerm and verify the executable and driver paths.

Avoid leaving a temporary local modification to wezterm.lua when
pulling, as it may conflict with the incoming configuration changes.

Do not run git pull against a release distribution that is actively
being used by btop4win.

## Runtime-generated files

### btop4win.sys

The LibreHardwareMonitor implementation used by btop4win v1.0.5
extracts its embedded kernel driver at runtime.

The generated driver is normally placed alongside btop4win.exe and
registered with Windows under the service name R0btop4win.

Each Windows machine creates and registers its own runtime copy
when needed.

The generated file must not be committed to Git.

Its service registration is not version-specific and can remain
behind after the application exits.

### Application logs

Runtime-generated application logs are also ignored by Git.

### btop.conf

The btop configuration file is intentionally tracked so that desired
configuration settings can be synchronized across machines.

Be aware that btop4win may modify this file during normal operation.

### ZIP archives

The original upstream ZIP archive is intentionally tracked.

Although this duplicates some of the extracted distribution's data,
it preserves the original release artifact for reference and recovery.

## Security considerations

btop4win-LHM runs with administrator privileges and uses a Windows
kernel driver for hardware monitoring.

Some historical releases have experienced Microsoft Defender
detections involving the bundled hardware monitoring driver.

Review upstream release notes and known issues when upgrading.

Do not disable Microsoft Defender, driver security features, or
other Windows security protections merely to make hardware
monitoring functionality work.

## Technical references

### LibreHardwareMonitor driver lifecycle

btop4win v1.0.5 bundles LibreHardwareMonitor v0.9.4.

The following source files document the driver lifecycle, including
runtime extraction, service registration, opening an existing
driver, and cleanup:

- https://github.com/LibreHardwareMonitor/LibreHardwareMonitor/blob/v0.9.4/LibreHardwareMonitorLib/Hardware/Ring0.cs
- https://github.com/LibreHardwareMonitor/LibreHardwareMonitor/blob/v0.9.4/LibreHardwareMonitorLib/Hardware/KernelDriver.cs

### Windows service management

- https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/sc-query
- https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/sc-delete
- https://learn.microsoft.com/en-us/windows/win32/services/controlling-a-service-using-sc

### WezTerm startup behavior

- https://wezterm.org/config/lua/gui-events/gui-startup.html

### Git ignore rules

- https://git-scm.com/docs/gitignore

#Requires -Version 5.1

<#
.SYNOPSIS
  Makes windows-human-keymap.ahk start at logon, elevated, with no UAC prompt.

.DESCRIPTION
  Registers (or re-registers) a Task Scheduler task that runs the keymap with administrator
  rights every time you log on, and then starts it straight away so there is no need to log
  off first.

  Run it again whenever this folder moves, AutoHotkey is reinstalled somewhere else, or a
  setting below changes: it replaces the existing task rather than adding a second one.

  The script asks for elevation itself (one UAC prompt), because creating a task that runs
  with the highest privileges requires administrator rights.

.PARAMETER Uninstall
  Removes the task and stops the running keymap. Nothing else is touched.

.PARAMETER AutoHotkeyPath
  Full path to the AutoHotkey v2 interpreter (AutoHotkey64.exe). Only needed if the script
  can't find it on its own.

.PARAMETER TaskUser
  The account the task is for. Filled in automatically; see "Who the task is for" below.

.EXAMPLE
  .\install-startup-task.ps1

.EXAMPLE
  .\install-startup-task.ps1 -Uninstall
#>

[CmdletBinding()]
param(
  [switch]$Uninstall,
  [string]$AutoHotkeyPath,
  [string]$TaskUser
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

#------------------------------------------------------------------------------------------
# What this installs
#------------------------------------------------------------------------------------------

# The task's name in Task Scheduler (it lives in the root folder of the Task Scheduler
# Library). This is also the handle for reloading the keymap after editing it:
#
#   Start-ScheduledTask -TaskName 'Windows Human Keymap (as Admin)'
#
# That works from an ordinary, unelevated shell and raises no UAC prompt.
$TaskName = 'Windows Human Keymap (as Admin)'

# Resolved from this file's own location, so the repository can live anywhere. The task
# stores the absolute path, though, so run this from the checkout that should stay in
# charge (the main worktree, not a short-lived one), and run it again if that ever moves.
$KeymapScript = Join-Path $PSScriptRoot 'windows-human-keymap.ahk'

# How long after logon to wait before starting, as an ISO 8601 duration ('' for none).
# The keymap's hotkeys depend on nothing that loads late, but its tray icon does: with no
# delay the task fires a few seconds before Explorer has created the taskbar, and the
# keymap then runs with no icon -- working, but with nothing to right-click to reload or
# exit it. A program normally gets a second chance, because the taskbar announces itself
# when it appears, but Windows does not deliver that announcement from Explorer to an
# elevated process. (Seen on a real logon: started 3 seconds before Explorer, no icon,
# hotkeys fine.) Ten seconds puts the start safely after the taskbar exists, at the cost
# of the shortcuts being absent for those first seconds of a session.
$LogonDelay = 'PT10S'

#------------------------------------------------------------------------------------------
# Why a scheduled task, and why elevated
#------------------------------------------------------------------------------------------
# Why elevated: Windows does not let a program see keystrokes that are on their way to a
# window owned by a more privileged process, nor send input or window messages to one.
# So an unelevated keymap goes dead whenever Task Manager, Registry Editor, an
# administrator terminal or an installer has focus -- and the goal is for a shortcut such
# as Ctrl+Q to behave the same in every program. Elevation is the only thing that fixes it.
#
# Why a scheduled task: it is the only startup mechanism that can start something elevated
# without a UAC prompt at every logon. The alternatives all fall short:
#   - Startup folder shortcut: cannot elevate quietly. "Run as administrator" on the
#     shortcut prompts at each logon, and Windows sometimes skips such shortcuts entirely.
#   - HKCU\...\Run registry value: same limitation, no elevation.
#   - AutoHotkey's UI Access mode (AutoHotkey64_UIA.exe): would also reach elevated
#     windows, without making the script an administrator, but it only exists when
#     AutoHotkey is installed under Program Files, which a per-user install is not.
#   - A Windows service: runs in a session with no desktop, so it can neither see the
#     keyboard nor show a tray icon.
#
# What elevation costs, so that it is a known trade and not a surprise:
#   - Anything the keymap starts with a plain `Run` is elevated too. A hotkey that
#     launches a program should start it through the shell (Explorer) instead, so the
#     program gets ordinary rights.
#   - The .ahk file sits in a folder you can write to without elevation, so anything
#     running as you can edit it and have its code run as administrator at the next
#     logon, with no prompt. The same is true of a per-user AutoHotkey install.
#   - An unelevated shell cannot close or replace the running keymap directly. Reload it
#     through the task (see $TaskName above).
#   - Still out of reach, elevated or not: UAC prompts and the lock screen, which run on
#     a separate secure desktop.

#------------------------------------------------------------------------------------------
# Who the task is for
#------------------------------------------------------------------------------------------
# The task must be registered for the account that is logged on, not the account that
# approved the UAC prompt. Those are the same on a machine where you are an administrator,
# but if UAC asked for a different administrator's password, the elevated copy of this
# script runs as that administrator. So the name is captured here, before elevating, and
# handed to the elevated copy as -TaskUser.
if (-not $TaskUser) {
  $TaskUser = [Security.Principal.WindowsIdentity]::GetCurrent().Name
}

#------------------------------------------------------------------------------------------
# Elevate
#------------------------------------------------------------------------------------------
$Identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$IsElevated = ([Security.Principal.WindowsPrincipal]$Identity).IsInRole(
  [Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $IsElevated) {
  # Relaunch with the same PowerShell that is running now (pwsh or Windows PowerShell).
  # -NoExit keeps the elevated window open, so the result can be read before closing it.
  $HostExe = (Get-Process -Id $PID).Path
  $Arguments = @('-NoProfile', '-NoExit', '-File', "`"$PSCommandPath`"", '-TaskUser', "`"$TaskUser`"")
  if ($Uninstall) {
    $Arguments += '-Uninstall'
  }
  if ($AutoHotkeyPath) {
    $Arguments += @('-AutoHotkeyPath', "`"$AutoHotkeyPath`"")
  }
  Write-Host 'Administrator rights are needed to manage the task. Approve the UAC prompt to continue.'
  try {
    Start-Process -FilePath $HostExe -Verb RunAs -ArgumentList $Arguments
  }
  catch {
    Write-Warning "Elevation was declined or failed, so nothing was changed. ($($_.Exception.Message))"
  }
  return
}

#------------------------------------------------------------------------------------------
# Helpers
#------------------------------------------------------------------------------------------

# AutoHotkey processes that are running this keymap, whoever started them. Their command
# lines are only readable from an elevated shell, which this is by now.
function Get-KeymapProcess {
  Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%'" |
  Where-Object {
    # Compared without regard to case, as Windows paths are.
    $_.CommandLine -and
    $_.CommandLine.IndexOf($KeymapScript, [StringComparison]::OrdinalIgnoreCase) -ge 0
  }
}

# Finds the AutoHotkey v2 interpreter. The `v2` folder is used on purpose: the installer
# updates it in place, so the task keeps working across AutoHotkey updates, whereas the
# versioned folders next to it (v2.0.19, ...) each pin one release.
function Resolve-AutoHotkey {
  if ($AutoHotkeyPath) {
    if (Test-Path -LiteralPath $AutoHotkeyPath -PathType Leaf) {
      return (Resolve-Path -LiteralPath $AutoHotkeyPath).Path
    }
    throw "-AutoHotkeyPath does not point at a file: $AutoHotkeyPath"
  }
  $InstallDirs = @()
  # The installer records where it put AutoHotkey: HKCU for a per-user install, HKLM for
  # an all-users one.
  foreach ($Key in 'HKCU:\Software\AutoHotkey', 'HKLM:\Software\AutoHotkey') {
    $Value = Get-ItemProperty -Path $Key -Name InstallDir -ErrorAction SilentlyContinue
    if ($Value) {
      $InstallDirs += $Value.InstallDir
    }
  }
  # The two default locations, in case the registry has nothing.
  $InstallDirs += (Join-Path $env:LOCALAPPDATA 'Programs\AutoHotkey')
  $InstallDirs += (Join-Path $env:ProgramFiles 'AutoHotkey')
  foreach ($Dir in $InstallDirs) {
    foreach ($Exe in 'v2\AutoHotkey64.exe', 'v2\AutoHotkey32.exe') {
      $Candidate = Join-Path $Dir $Exe
      if (Test-Path -LiteralPath $Candidate -PathType Leaf) {
        return $Candidate
      }
    }
  }
  throw 'Could not find AutoHotkey v2. Install it, or pass -AutoHotkeyPath <path to AutoHotkey64.exe>.'
}

# Parses a script without running it, and returns AutoHotkey's exit code (0 means it parses)
# with whatever it printed. AutoHotkey is a windowed program, which PowerShell does not wait
# for when it is simply called, so it is started with -Wait and its output goes to files.
# /ErrorStdOut sends a parse error to that output (the error stream) instead of opening a dialog.
function Test-AutoHotkeyScript([string]$Interpreter, [string]$ScriptPath) {
  $OutputFile = [IO.Path]::GetTempFileName()
  $ErrorFile = [IO.Path]::GetTempFileName()
  try {
    $Process = Start-Process -FilePath $Interpreter `
      -ArgumentList "/ErrorStdOut /validate `"$ScriptPath`"" `
      -Wait -PassThru -WindowStyle Hidden `
      -RedirectStandardOutput $OutputFile -RedirectStandardError $ErrorFile
    return [pscustomobject]@{
      ExitCode = $Process.ExitCode
      Output   = "$(Get-Content -LiteralPath $OutputFile -Raw)$(Get-Content -LiteralPath $ErrorFile -Raw)".Trim()
    }
  }
  finally {
    Remove-Item -LiteralPath $OutputFile, $ErrorFile -ErrorAction SilentlyContinue
  }
}
#------------------------------------------------------------------------------------------
# Uninstall
#------------------------------------------------------------------------------------------
if ($Uninstall) {
  if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    Write-Host "Removed the task '$TaskName'."
  }
  else {
    Write-Host "There is no task named '$TaskName'."
  }
  # Removing a task does not end what it started, so stop the keymap as well. Ending it
  # abruptly is harmless: it holds no state, and its hotkeys simply stop.
  $Running = @(Get-KeymapProcess)
  foreach ($Process in $Running) {
    Stop-Process -Id $Process.ProcessId -Force
  }
  Write-Host "Stopped $($Running.Count) running keymap process(es)."
  return
}

#------------------------------------------------------------------------------------------
# Check before changing anything
#------------------------------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $KeymapScript -PathType Leaf)) {
  throw "Could not find the keymap script: $KeymapScript"
}
$AutoHotkey = Resolve-AutoHotkey

# Parse the keymap without running it. A script with a syntax error would otherwise be
# registered happily and then greet every logon with an error dialog.
$Validation = Test-AutoHotkeyScript $AutoHotkey $KeymapScript
if ($Validation.ExitCode -ne 0) {
  throw "The keymap does not parse, so nothing was changed:`n$($Validation.Output)"
}

#------------------------------------------------------------------------------------------
# The task
#------------------------------------------------------------------------------------------

# --- Action: what to run -----------------------------------------------------------------
# The interpreter is named explicitly, with the script as its argument. Pointing the action
# at the .ahk instead would rely on the .ahk file association, which is per-user, can be
# missing, and can point at a launcher that picks a different AutoHotkey version.
# The script path is quoted because it may contain spaces. The working directory is not:
# that field rejects quotes.
$Action = New-ScheduledTaskAction `
  -Execute $AutoHotkey `
  -Argument "`"$KeymapScript`"" `
  -WorkingDirectory $PSScriptRoot

# --- Trigger: when to run ----------------------------------------------------------------
# At logon of this one account. Not at startup: before anyone has logged on there is no
# desktop to attach a keyboard hook or a tray icon to. Not for every user: the script lives
# in one person's folder, and other accounts should not get someone else's keymap elevated.
# Unlocking, or reconnecting to a session, needs no trigger, because the keymap keeps
# running across both.
$Trigger = New-ScheduledTaskTrigger -AtLogOn -User $TaskUser
if ($LogonDelay) {
  $Trigger.Delay = $LogonDelay
}

# --- Principal: as whom, and with what rights --------------------------------------------
# -LogonType Interactive is "Run only when user is logged on". The task runs inside your
#   own desktop session, which is where the keyboard and the tray are, and no password is
#   stored. The alternative ("Run whether user is logged on or not") runs in a session with
#   no desktop, where a keymap can do nothing.
# -RunLevel Highest is "Run with highest privileges": the setting this whole task exists
#   for. It means the highest rights the account has, so for an account that is not an
#   administrator the keymap still starts, just unelevated.
$Principal = New-ScheduledTaskPrincipal -UserId $TaskUser -LogonType Interactive -RunLevel Highest

# --- Settings ----------------------------------------------------------------------------
# Here the keymap *is* the task's process: it runs for as long as you are logged on. So
# every setting that ends or blocks a task applies to it directly, and several defaults
# are wrong for something meant to stay up.
#
# One wrinkle: when the keymap reloads itself after a save, the reloaded copy is a new
# process that Task Scheduler does not track. From then on the task's state reads Ready
# instead of Running, and `Stop-ScheduledTask` no longer reaches the keymap (exit it from
# its tray icon, or run this script with -Uninstall). That is left as it is on purpose:
# the copy keeps its administrator rights, starting the task again still replaces it, and
# the alternative -- having the keymap restart itself through the task -- would tie the
# .ahk to this task's name and break running it by hand.
#
# -AllowStartIfOnBatteries
#     Default: don't start on battery. Booting a laptop unplugged would give no keymap and
#     nothing on screen to say why.
# -DontStopIfGoingOnBatteries
#     Default: end the task when the machine switches to battery. Unplugging the laptop
#     would kill the keymap.
# -ExecutionTimeLimit 0
#     Default: end the task after 72 hours. A session that stays logged on over a long
#     weekend would lose the keymap on day three. Zero means no limit.
# -Priority 4
#     Default: 7, which runs the process at below-normal CPU priority (and lowered I/O and
#     memory priority), as if it were background maintenance. A keymap sits in the path of
#     every keystroke: when the machine is busy, a starved keyboard hook makes typing lag,
#     and Windows silently drops a hook that answers too slowly. 4 is the normal priority
#     an ordinary desktop program gets. (Anything from 4 to 6 is normal CPU priority.)
# -MultipleInstances Parallel
#     Default: IgnoreNew, where starting a task that is already running does nothing. With
#     Parallel, starting the task again launches a second copy, and the keymap's own
#     `#SingleInstance Force` has that copy replace the first. That makes
#     `Start-ScheduledTask` a one-command reload after editing the keymap.
# -Compatibility Win8
#     "Configure for" the newest task format these cmdlets offer (it covers Windows 10 and
#     11). The oldest format, the default, lacks some of the settings above.
#
# Left at their defaults on purpose:
#   Allow the task to be run on demand: yes. That is what makes the reload above work.
#   Allow hard termination: yes, so `Stop-ScheduledTask` can end it (until its first reload).
#   Hidden: no. It should be easy to find in Task Scheduler.
#   Run only if idle / only if a network is available / wake the computer to run: no.
#     None is a condition for a keymap. (The idle sub-settings, "stop on idle end" and
#     "restart on idle", only apply to tasks that wait for idle, so they are inert here.)
#   Run as soon as possible after a missed start: no. It concerns missed time-based
#     schedules, and a logon cannot be missed.
#   Restart on failure: no. The likely failure is a syntax error in the keymap, and
#     retrying that only stacks up identical error dialogs. The check above catches it at
#     install time; after an edit, the dialog itself says what to fix.
$Settings = New-ScheduledTaskSettingsSet `
  -AllowStartIfOnBatteries `
  -DontStopIfGoingOnBatteries `
  -ExecutionTimeLimit ([TimeSpan]::Zero) `
  -Priority 4 `
  -MultipleInstances Parallel `
  -Compatibility Win8

# --- Register ----------------------------------------------------------------------------
# The description is what shows up in Task Scheduler, so it says where the task came from
# and how to change it.
$Description = "Starts windows-human-keymap.ahk elevated at logon, so its shortcuts also work " +
"while an administrator window is focused. Created by $PSCommandPath; run that script " +
"again to update this task, or with -Uninstall to remove it."

$Task = New-ScheduledTask -Action $Action -Trigger $Trigger -Principal $Principal `
  -Settings $Settings -Description $Description

# -Force replaces a task of the same name, which is what makes running this again safe.
Register-ScheduledTask -TaskName $TaskName -InputObject $Task -Force | Out-Null
Write-Host "Registered the task '$TaskName' for $TaskUser."
Write-Host "  Runs:  `"$AutoHotkey`" `"$KeymapScript`""

#------------------------------------------------------------------------------------------
# Start it now
#------------------------------------------------------------------------------------------
# No need to log off and on. If a copy is already running, elevated or not, the new
# elevated one replaces it (`#SingleInstance Force` in the keymap).
Start-ScheduledTask -TaskName $TaskName
Start-Sleep -Seconds 2
$Running = @(Get-KeymapProcess)
if ($Running.Count -eq 1) {
  Write-Host "The keymap is running (process $($Running[0].ProcessId)), and will start at every logon."
}
else {
  Write-Warning "Expected 1 running keymap process but found $($Running.Count). Check the tray, and the task's history in Task Scheduler."
}
Write-Host ''
Write-Host "Reload after editing the keymap:  Start-ScheduledTask -TaskName '$TaskName'"
Write-Host "Remove:                           .\$(Split-Path -Leaf $PSCommandPath) -Uninstall"

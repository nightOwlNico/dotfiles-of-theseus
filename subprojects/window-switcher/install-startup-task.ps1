#Requires -Version 5.1

<#
.SYNOPSIS
  Makes the app switcher and the window switcher start at logon, elevated, with no UAC
  prompt.

.DESCRIPTION
  Registers (or re-registers) a Task Scheduler task that runs
  start-both-window-and-app-switcher.ahk with administrator rights every time you log on,
  and then starts it straight away so there is no need to log off first.

  Run it again whenever this folder moves, AutoHotkey is reinstalled somewhere else, or a
  setting below changes: it replaces the existing task rather than adding a second one.

  The script asks for elevation itself (one UAC prompt), because creating a task that runs
  with the highest privileges requires administrator rights.

.PARAMETER Uninstall
  Removes the task and stops both running switchers. Nothing else is touched.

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
# Library). This is also the handle for restarting both switchers after editing them:
#
#   Start-ScheduledTask -TaskName 'Start Both Window and App Switcher (as Admin)'
#
# That works from an ordinary, unelevated shell and raises no UAC prompt.
$TaskName = 'Start Both Window and App Switcher (as Admin)'

# Resolved from this file's own location, so the repository can live anywhere. The task
# stores the absolute path, though, so run this from the checkout that should stay in
# charge (the main worktree, not a short-lived one), and run it again if that ever moves.
#
# The task runs the launcher, not the switchers. The launcher starts both switchers and
# exits about a second later. A program started by an elevated program is elevated too,
# so one elevated task is enough for both. The "Settings" section below depends on this
# arrangement; read it before pointing the task straight at a switcher.
$LauncherScript = Join-Path $PSScriptRoot 'start-both-window-and-app-switcher.ahk'
$SwitcherScripts = @(
  (Join-Path $PSScriptRoot 'app-switcher.ahk'),
  (Join-Path $PSScriptRoot 'window-switcher.ahk')
)

# How long after logon to wait before starting, as an ISO 8601 duration ('' for none).
# Ten seconds keeps the switchers from racing the shell: both work against the taskbar
# and Explorer's list of windows, which are still coming up in the first moments of a
# session. Until the task fires, Alt+Tab is simply Windows' own switcher, so the cost of
# the delay is small, but it is a cost, which is why this is not longer.
$LogonDelay = 'PT10S'

#------------------------------------------------------------------------------------------
# Why a scheduled task, and why elevated
#------------------------------------------------------------------------------------------
# Why elevated: Windows does not let a program see keystrokes that are on their way to a
# window owned by a more privileged process, nor inspect or change such a window. For
# unelevated switchers that means, whenever Task Manager, Registry Editor, an administrator
# terminal or an installer is involved:
#   - Alt+Tab and Alt+` never reach the scripts while such a window has focus, and Windows'
#     own switcher appears instead. You can switch to that window but not away from it.
#   - The window cannot be identified (its application ID and process path are
#     unreadable), so it cannot be grouped with its application.
#   - The window switcher cannot hide it from the native task switcher, so it shows up as
#     an extra entry while cycling through another application's windows.
# Both switchers also need to run at the same level as each other, which a single elevated
# launcher guarantees.
#
# Why a scheduled task: it is the only startup mechanism that can start something elevated
# without a UAC prompt at every logon. The alternatives all fall short:
#   - Startup folder shortcut: cannot elevate quietly. "Run as administrator" on the
#     shortcut prompts at each logon, and Windows sometimes skips such shortcuts entirely.
#   - HKCU\...\Run registry value: same limitation, no elevation.
#   - AutoHotkey's UI Access mode (AutoHotkey64_UIA.exe): only exists when AutoHotkey is
#     installed under Program Files, and it lifts the limits on keystrokes and messages
#     but not on reading another process's details, which the switchers also need.
#   - A Windows service: runs in a session with no desktop, so it can neither see the
#     keyboard nor draw a panel.
#
# What elevation costs, so that it is a known trade and not a surprise:
#   - The .ahk files sit in a folder you can write to without elevation, so anything
#     running as you can edit them and have its code run as administrator at the next
#     logon, with no prompt. The same is true of a per-user AutoHotkey install.
#   - An unelevated shell cannot close or replace the running switchers directly, and
#     starting a switcher's .ahk by hand while the elevated pair is running leaves two
#     copies fighting over the same keys. Restart them through the task (see $TaskName).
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
  } catch {
    Write-Warning "Elevation was declined or failed, so nothing was changed. ($($_.Exception.Message))"
  }
  return
}

#------------------------------------------------------------------------------------------
# Helpers
#------------------------------------------------------------------------------------------

# AutoHotkey processes that are running one of the two switchers, whoever started them.
# Their command lines are only readable from an elevated shell, which this is by now.
function Get-SwitcherProcess {
  Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%'" |
    Where-Object {
      $CommandLine = $_.CommandLine
      # Compared without regard to case, as Windows paths are.
      $CommandLine -and @($SwitcherScripts | Where-Object {
          $CommandLine.IndexOf($_, [StringComparison]::OrdinalIgnoreCase) -ge 0
        }).Count -gt 0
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
  } finally {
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
  } else {
    Write-Host "There is no task named '$TaskName'."
  }
  # Removing the task does not end the switchers: they were started by the launcher, and
  # Task Scheduler never counted them as part of the task. So stop them here.
  #
  # This ends them abruptly, without their exit handlers. That only matters in the instant
  # the window switcher has windows hidden from the task switcher, which is while Alt is
  # held during an Alt+` -- not something that can be happening while you run this.
  $Running = @(Get-SwitcherProcess)
  foreach ($Process in $Running) {
    Stop-Process -Id $Process.ProcessId -Force
  }
  Write-Host "Stopped $($Running.Count) running switcher process(es)."
  return
}

#------------------------------------------------------------------------------------------
# Check before changing anything
#------------------------------------------------------------------------------------------
foreach ($File in @($LauncherScript) + $SwitcherScripts) {
  if (-not (Test-Path -LiteralPath $File -PathType Leaf)) {
    throw "Could not find $File"
  }
}
$AutoHotkey = Resolve-AutoHotkey

# Parse each script without running it. A script with a syntax error would otherwise be
# registered happily and then greet every logon with an error dialog. Validating the two
# switchers also covers the files they include (logical-app.ahk, app-switcher-style.ahk).
foreach ($File in @($LauncherScript) + $SwitcherScripts) {
  $Validation = Test-AutoHotkeyScript $AutoHotkey $File
  if ($Validation.ExitCode -ne 0) {
    throw "$File does not parse, so nothing was changed:`n$($Validation.Output)"
  }
}

#------------------------------------------------------------------------------------------
# The task
#------------------------------------------------------------------------------------------

# --- Action: what to run -----------------------------------------------------------------
# The interpreter is named explicitly, with the launcher as its argument. Pointing the
# action at the .ahk instead would rely on the .ahk file association, which is per-user,
# can be missing, and can point at a launcher that picks a different AutoHotkey version.
# The script path is quoted because it may contain spaces. The working directory is not:
# that field rejects quotes.
$Action = New-ScheduledTaskAction `
  -Execute $AutoHotkey `
  -Argument "`"$LauncherScript`"" `
  -WorkingDirectory $PSScriptRoot

# --- Trigger: when to run ----------------------------------------------------------------
# At logon of this one account. Not at startup: before anyone has logged on there is no
# desktop to attach a keyboard hook or a panel to. Not for every user: the scripts live in
# one person's folder, and other accounts should not get someone else's scripts elevated.
# Unlocking, or reconnecting to a session, needs no trigger, because the switchers keep
# running across both.
$Trigger = New-ScheduledTaskTrigger -AtLogOn -User $TaskUser
if ($LogonDelay) {
  $Trigger.Delay = $LogonDelay
}

# --- Principal: as whom, and with what rights --------------------------------------------
# -LogonType Interactive is "Run only when user is logged on". The task runs inside your
#   own desktop session, which is where the keyboard and the windows are, and no password
#   is stored. The alternative ("Run whether user is logged on or not") runs in a session
#   with no desktop, where the switchers can neither see the keyboard nor draw a panel.
# -RunLevel Highest is "Run with highest privileges": the setting this whole task exists
#   for. It means the highest rights the account has, so for an account that is not an
#   administrator the switchers still start, just unelevated.
$Principal = New-ScheduledTaskPrincipal -UserId $TaskUser -LogonType Interactive -RunLevel Highest

# --- Settings ----------------------------------------------------------------------------
# What the task runs is the launcher, which is gone about a second after it starts. Task
# Scheduler does not count the two switchers it leaves behind as part of the task: while
# they run, the task's state reads Ready, not Running, and ending the task would not end
# them. So a setting falls into one of two groups: those that decide whether and how the
# launcher *starts*, which matter a great deal, and those that would *end* a running task,
# which can only ever reach a launcher that has already exited.
#
# That is deliberate. If the window switcher were the task's own process, anything that
# ends the task would kill it without warning, and a kill in the middle of an Alt+` leaves
# windows hidden from the taskbar. Keep the launcher in between.
#
# Settings that govern the start:
#
# -AllowStartIfOnBatteries
#     Default: don't start on battery. Booting a laptop unplugged would give no switchers
#     and nothing on screen to say why.
# -Priority 4
#     Default: 7, which runs the process at below-normal CPU priority (and lowered I/O and
#     memory priority), as if it were background maintenance. It does not stop at the
#     launcher: a process started by a below-normal process is below-normal too, so both
#     switchers would inherit it for as long as they run. They sit in the path of every
#     keystroke and draw a panel that should appear instantly: when the machine is busy, a
#     starved keyboard hook makes typing lag, and Windows silently drops a hook that
#     answers too slowly. 4 is the normal priority an ordinary desktop program gets.
#     (Anything from 4 to 6 is normal CPU priority.)
# -Compatibility Win8
#     "Configure for" the newest task format these cmdlets offer (it covers Windows 10 and
#     11). The oldest format, the default, lacks some of the settings here.
#
# Settings that would end a running task. They cannot reach the switchers, but they are
# set to the harmless value anyway, so that the task stays correct if the launcher ever
# becomes long-running, and so that nobody reading it in Task Scheduler has to work out
# whether "stop on battery" is a problem:
#
# -DontStopIfGoingOnBatteries
#     Default: end the task when the machine switches to battery.
# -ExecutionTimeLimit 0
#     Default: end the task after 72 hours. Zero means no limit. A short limit would not
#     be an improvement: the one time the launcher lingers is when it is showing an error
#     about a missing file, and that message should stay up until it is read.
# -MultipleInstances IgnoreNew
#     What happens if the task is started while it is still running. The launcher normally
#     exits long before that is possible, so starting the task again is always a clean
#     restart: a new launcher starts new switchers, and each switcher's own
#     `#SingleInstance Force` has it replace the copy already running. IgnoreNew (the
#     default, stated here to be explicit) only comes into play if a launcher is stuck on
#     an error message, where it keeps a second identical message from stacking on top.
#
# Left at their defaults on purpose:
#   Allow the task to be run on demand: yes. That is what makes the restart above work.
#   Allow hard termination: yes, so `Stop-ScheduledTask` can end a stuck launcher.
#   Hidden: no. It should be easy to find in Task Scheduler.
#   Run only if idle / only if a network is available / wake the computer to run: no.
#     None is a condition for the switchers. (The idle sub-settings, "stop on idle end"
#     and "restart on idle", only apply to tasks that wait for idle, so they are inert.)
#   Run as soon as possible after a missed start: no. It concerns missed time-based
#     schedules, and a logon cannot be missed.
#   Restart on failure: no. It would restart the launcher, not a switcher that crashed
#     later, and a launcher that failed once (AutoHotkey or a script missing) fails the
#     same way on every retry.
$Settings = New-ScheduledTaskSettingsSet `
  -AllowStartIfOnBatteries `
  -DontStopIfGoingOnBatteries `
  -ExecutionTimeLimit ([TimeSpan]::Zero) `
  -Priority 4 `
  -MultipleInstances IgnoreNew `
  -Compatibility Win8

# --- Register ----------------------------------------------------------------------------
# The description is what shows up in Task Scheduler, so it says where the task came from
# and how to change it.
$Description = "Starts the app switcher and the window switcher elevated at logon, so their " +
  "shortcuts also work while an administrator window is focused. Created by $PSCommandPath; " +
  "run that script again to update this task, or with -Uninstall to remove it."

$Task = New-ScheduledTask -Action $Action -Trigger $Trigger -Principal $Principal `
  -Settings $Settings -Description $Description

# -Force replaces a task of the same name, which is what makes running this again safe.
Register-ScheduledTask -TaskName $TaskName -InputObject $Task -Force | Out-Null
Write-Host "Registered the task '$TaskName' for $TaskUser."
Write-Host "  Runs:  `"$AutoHotkey`" `"$LauncherScript`""

#------------------------------------------------------------------------------------------
# Start it now
#------------------------------------------------------------------------------------------
# No need to log off and on, and the logon delay does not apply to a manual start. If the
# switchers are already running, elevated or not, the new elevated ones replace them
# (`#SingleInstance Force` in each switcher).
Start-ScheduledTask -TaskName $TaskName
Start-Sleep -Seconds 3
$Running = @(Get-SwitcherProcess)
if ($Running.Count -eq $SwitcherScripts.Count) {
  Write-Host "Both switchers are running, and will start at every logon."
} else {
  Write-Warning "Expected $($SwitcherScripts.Count) running switcher processes but found $($Running.Count). Check the tray, and the task's history in Task Scheduler."
}
Write-Host ''
Write-Host "Restart after editing a switcher:  Start-ScheduledTask -TaskName '$TaskName'"
Write-Host "Remove:                            .\$(Split-Path -Leaf $PSCommandPath) -Uninstall"

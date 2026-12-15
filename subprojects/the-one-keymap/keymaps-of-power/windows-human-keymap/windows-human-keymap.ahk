; ================================ Script Setup ================================
; Keep this section. Without `#SingleInstance Force`, starting the startup task again asks
; before replacing the running keymap instead of reloading it.
#Requires AutoHotkey v2.0
; The v2 default is #SingleInstance Prompt, which asks before replacing a running copy.
; Force replaces it silently, which is what lets the startup task (see
; install-startup-task.ps1) be started again as a one-command reload.
#SingleInstance Force
; ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Script Setup ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

; =================================== Keymap ===================================
; Everything in this section is free to change. Saving the file applies it.

; Ctrl+Q in Google Chrome quits Chrome (Alt+F, then X) - AutoHotkey v2 syntax
#HotIf WinActive("ahk_exe chrome.exe")
^q:: {
  Send("!f")
  Sleep(10) ; Wait 10ms for the menu to open
  Send("x")
}
#HotIf

; ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Keymap ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

; =============================== Reload On Save ===============================
; Keep this section. If a saved version of this file doesn't contain it (deleted, or
; commented out), that version loads once and then never notices another save. If that
; happens, restore the section and restart the keymap:
;   Start-ScheduledTask -TaskName 'Windows Human Keymap (as Admin)'
;
; AutoHotkey reads a script once, when it starts, so an edit does nothing until the script is
; reloaded. This watches this file and reloads it when it changes on disk -- however the
; change got there: Ctrl+S, auto-save, a formatter, `git pull`. `Reload` keeps the rights
; the script already has, so a keymap started elevated comes back elevated.
;
; It polls once a second instead of subscribing to change notifications: reading one file's
; timestamp and size costs nothing measurable, and it sidesteps the ways editors save (write
; to a temporary file, then rename over the original) that make notifications arrive in
; confusing bursts.
;
; If this keymap is ever split into several files, add each `#Include`d file to this list:
; includes aren't discovered automatically.
ReloadWhenScriptFilesChange([A_ScriptFullPath])

; File path -> the timestamp-and-size it had when last looked at.
ReloadWhenScriptFilesChange(Files) {
  global WatchedScriptFiles := Map()
  for File in Files {
    WatchedScriptFiles[File] := ScriptFileStamp(File)
  }
  SetTimer(CheckScriptFilesForChanges, 1000)
  ; Confirm a reload once it has actually happened. `Reload` starts the new copy with
  ; "/restart" on its command line, so this shows after a save has been applied and not at
  ; logon or when the script is started by hand. Showing it from the new copy means the
  ; message is true by the time it appears, and that it can stay up long enough to read
  ; without holding the reload back. It closes by itself and never takes the focus.
  if InStr(DllCall("GetCommandLine", "str"), "/restart") {
    Splash := Gui("+AlwaysOnTop +Disabled -SysMenu +Owner", "AHK Auto-Reload")
    Splash.Add("Text", , "`n  Reloaded " A_ScriptName "  `n")
    Splash.Show("NoActivate")
    SetTimer(() => Splash.Destroy(), -1500)
  }
}

; Modification time alone only has one-second resolution, so the size is included to catch
; two saves within the same second. "" means the file is missing right now, which happens
; for an instant during a save-by-rename.
ScriptFileStamp(File) {
  try {
    return FileGetTime(File, "M") "|" FileGetSize(File)
  } catch {
    return ""
  }
}

CheckScriptFilesForChanges() {
  ; True from the tick a change is first seen until the files have stopped changing.
  static ChangePending := false
  ChangedThisTick := false
  AnyMissing := false
  for File, OldStamp in WatchedScriptFiles {
    NewStamp := ScriptFileStamp(File)
    if (NewStamp = "") {
      AnyMissing := true
    } else if (NewStamp != OldStamp) {
      WatchedScriptFiles[File] := NewStamp
      ChangedThisTick := true
    }
  }
  if ChangedThisTick {
    ChangePending := true
  }
  ; Wait for a tick in which nothing moved, so that a save still in progress (or a
  ; formatter rewriting the file just after it) is never loaded half-written.
  if (!ChangePending || ChangedThisTick || AnyMissing) {
    return
  }
  ChangePending := false
  ; If the new version doesn't load -- a syntax error, say -- AutoHotkey shows the error and
  ; this instance simply carries on running the old code. The stamp was already updated
  ; above, so it won't try again until the file is saved again.
  Reload
}
; ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Reload On Save ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

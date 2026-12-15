# ============================ Dotfiles Verification ===========================
# Maps each application's native configuration location to its expected
# symbolic link target within the dotfiles-of-theseus repository.
#
# This mapping also serves as documentation of the configuration locations,
# avoiding the need to maintain a separate, redundant list of paths.
#
# Run test-dotfiles to verify that each native configuration location:
#   1. Exists.
#   2. Is a symbolic link.
#   3. Points to the correct repository file.
#   4. Has an existing target file.
function test-dotfiles {
  $links = [ordered]@{
    # PowerShell
    "$PROFILE"                             = "$HOME\dotfiles-of-theseus\environments\windows-powershell\powershell.ps1"
    # WezTerm
    "$HOME\.wezterm.lua"                   = "$HOME\dotfiles-of-theseus\environments\shared\wezterm.lua"
    # Starship
    "$HOME\.config\starship.toml"          = "$HOME\dotfiles-of-theseus\environments\shared\starship.toml"
    # LSD
    "$HOME\.config\lsd\config.yaml"        = "$HOME\dotfiles-of-theseus\environments\shared\lsd.yaml"
    # Fastfetch
    "$HOME\.config\fastfetch\config.jsonc" = "$HOME\dotfiles-of-theseus\environments\shared\fastfetch.jsonc"
    # Worktrunk
    "$env:APPDATA\worktrunk\config.toml"   = "$HOME\dotfiles-of-theseus\environments\windows-powershell\worktrunk.toml"
    # Visual Studio Code
    "$env:APPDATA\Code\User\settings.json" = "$HOME\dotfiles-of-theseus\environments\shared\vscode.settings.jsonc"
  }

  foreach ($entry in $links.GetEnumerator()) {
    $link = Get-Item -LiteralPath $entry.Key -ErrorAction SilentlyContinue

    if ($null -eq $link) {
      Write-Host "FAIL: $($entry.Key) - Missing" -ForegroundColor Red
    }
    elseif ($link.LinkType -ne "SymbolicLink") {
      Write-Host "FAIL: $($entry.Key) - Not a symbolic link" -ForegroundColor Red
    }
    elseif ($link.Target -ne $entry.Value) {
      Write-Host "FAIL: $($entry.Key) - Incorrect target" -ForegroundColor Red
    }
    elseif (-not (Test-Path -LiteralPath $entry.Value -PathType Leaf)) {
      Write-Host "FAIL: $($entry.Key) - Target file does not exist" -ForegroundColor Red
    }
    else {
      Write-Host "PASS: $($entry.Key)" -ForegroundColor Green
    }
  }
}
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Dotfiles Verification ^^^^^^^^^^^^^^^^^^^^^^^^^^^

# ======================== Cli Utilities With No Config ========================
# coreutils
# bat
# tlrc (tldr)
# ^^^^^^^^^^^^^^^^^^^^^^^^ Cli Utilities With No Config ^^^^^^^^^^^^^^^^^^^^^^^^

# ============================= Rust / MSVC Setup =============================
# Rust's Windows MSVC toolchain needs Microsoft's compiler/linker environment
# when Cargo builds an executable. Keep the normal shell environment unchanged
# until Cargo is actually used. On the first Cargo command in each PowerShell
# session, locate the installed Visual Studio Build Tools with vswhere and
# initialize the MSVC developer environment. Subsequent Cargo commands reuse
# that environment because Visual Studio sets VSCMD_VER after initialization.
#
# Calling cargo.exe explicitly inside the function avoids recursively calling
# this PowerShell wrapper.
function cargo {
  if (-not $env:VSCMD_VER) {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"

    if (-not (Test-Path $vswhere)) {
      throw "Visual Studio Locator (vswhere.exe) was not found."
    }

    $vsPath = & $vswhere `
      -latest `
      -products * `
      -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
      -property installationPath

    if (-not $vsPath) {
      throw "Visual Studio Build Tools with the MSVC x64/x86 toolchain were not found."
    }

    $devShell = Join-Path $vsPath "Common7\Tools\Launch-VsDevShell.ps1"

    if (-not (Test-Path $devShell)) {
      throw "Visual Studio Developer PowerShell initializer was not found at '$devShell'."
    }

    try {
      & $devShell `
        -Arch amd64 `
        -HostArch amd64 `
        -SkipAutomaticLocation
    }
    finally {
      # DISABLED: the moon-icon-daemon repo is no longer used for anything.
      # # Restore icons after Visual Studio changes the environment.
      # if ($null -ne $global:MoonIconDaemonWatcher) {
      #   $global:MoonIconDaemonWatcher.Sync()
      # }
    }

    if (-not $env:VSCMD_VER) {
      throw "The Visual Studio MSVC developer environment failed to initialize."
    }
  }

  & cargo.exe @args
}
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Rust / MSVC Setup ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

# ============================ Custom ls Using lsd ============================
function custom-lsd-ls { lsd --long $args }
Set-Alias -Name ls -Value custom-lsd-ls -Option AllScope
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Custom ls Using lsd ^^^^^^^^^^^^^^^^^^^^^^^^^^^^

# ============================= ls After Every cd =============================
# Decode native command output as UTF-8 so LSD icons display correctly.
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

# Run the ls after a successful directory change.
$ExecutionContext.SessionState.InvokeCommand.LocationChangedAction = {
  Write-Host
  ls | Out-Host
}
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ ls After Every cd ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

# DISABLED: the moon-icon-daemon repo is no longer used for anything. Its
# daemon and scheduled task were removed and the repo was archived on GitHub,
# so this profile must not load any script from it.
# # Keep MOON_ICON synchronized with Moon Icon Daemon's published icon.
# . 'D:\dev\moon-icon-daemon\shell-scripts\sync-moon-icon.ps1'

# ================== Shell Integration for WezTerm + Starship ==================
# https://wezterm.org/shell-integration.html#osc-7-on-windows-with-powershell-with-starship
$prompt = ""
function Invoke-Starship-PreCommand {
  $current_location = $executionContext.SessionState.Path.CurrentLocation
  if ($current_location.Provider.Name -eq "FileSystem") {
    $ansi_escape = [char]27
    $provider_path = $current_location.ProviderPath -replace "\\", "/"
    $prompt = "$ansi_escape]7;file://${env:COMPUTERNAME}/${provider_path}$ansi_escape\"
  }
  $host.ui.Write($prompt)
}
# ^^^^^^^^^^^^^^^^^^ Shell Integration for WezTerm + Starship ^^^^^^^^^^^^^^^^^^

# ================================== Worktrunk ==================================
if (Get-Command wt -ErrorAction SilentlyContinue) { Invoke-Expression (& wt config shell init powershell | Out-String) }
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Worktrunk ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

# ================================== Starshp ==================================
# https://starship.rs/#powershell
# "Add the following to the end of Microsoft.PowerShell_profile.ps1"
Invoke-Expression (&starship init powershell)
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Starshp ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

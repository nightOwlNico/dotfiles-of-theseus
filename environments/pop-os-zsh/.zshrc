# Created by newuser for 5.8.1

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
    local -a links=(
        # Zsh
        "$HOME/.zshrc"                        "$HOME/dotfiles-of-theseus/environments/pop-os-zsh/.zshrc"
        # WezTerm
        "$HOME/.wezterm.lua"                   "$HOME/dotfiles-of-theseus/environments/shared/wezterm.lua"
        # Starship
        "$HOME/.config/starship.toml"         "$HOME/dotfiles-of-theseus/environments/shared/starship.toml"
        # LSD
        "$HOME/.config/lsd/config.yaml"       "$HOME/dotfiles-of-theseus/environments/shared/lsd.yaml"
        # Fastfetch
        "$HOME/.config/fastfetch/config.jsonc" "$HOME/dotfiles-of-theseus/environments/shared/fastfetch.jsonc"
        # Worktrunk
        # TODO: Add native configuration location and repository target
        # once Worktrunk is configured for Pop!_OS.
        # Visual Studio Code
        "$HOME/.config/Code/User/settings.json" "$HOME/dotfiles-of-theseus/environments/shared/vscode.settings.jsonc"
    )

    local native target
    local failed=0

    for native target in "${links[@]}"; do
        if [[ ! -e "$native" && ! -L "$native" ]]; then
            printf '\033[31mFAIL: %s - Missing\033[0m\n' "$native"
            failed=1
        elif [[ ! -L "$native" ]]; then
            printf '\033[31mFAIL: %s - Not a symbolic link\033[0m\n' "$native"
            failed=1
        elif [[ "$(readlink -- "$native")" != "$target" ]]; then
            printf '\033[31mFAIL: %s - Incorrect target\033[0m\n' "$native"
            failed=1
        elif [[ ! -f "$target" ]]; then
            printf '\033[31mFAIL: %s - Target file does not exist\033[0m\n' "$native"
            failed=1
        else
            printf '\033[32mPASS: %s\033[0m\n' "$native"
        fi
    done

    return "$failed"
}
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Dotfiles Verification ^^^^^^^^^^^^^^^^^^^^^^^^^^^

eval "$(starship init zsh)"

alias windows='sudo efibootmgr -n 0000 && reboot'

# Work laptop optical audio bridge
alias audio-status='wpctl status'

AUDIO_BRIDGE_SOURCE="alsa_input.usb-HiFimeDIY_SA9227_USB_Audio-01.iec958-stereo"

_audio_loopback_ids() {
  local modules

  modules=$(pactl list short modules) || return 1

  awk -v source="$AUDIO_BRIDGE_SOURCE" '
        $2 == "module-loopback" {
            for (i = 3; i <= NF; i++) {
                if ($i == "source=" source) {
                    print $1
                    break
                }
            }
        }
    ' <<<"$modules"
}

audio-start() {
  local sources modules

  sources=$(pactl list short sources) || return 1

  if ! awk -v source="$AUDIO_BRIDGE_SOURCE" '
        $2 == source { found = 1 }
        END { exit !found }
    ' <<<"$sources"; then
    echo "❌ S2 Digi source not detected."
    return 1
  fi

  modules=$(_audio_loopback_ids) || return 1

  if [[ -n "$modules" ]]; then
    echo "ℹ️ Loopback already active."
    return 0
  fi

  pactl load-module module-loopback \
    source="$AUDIO_BRIDGE_SOURCE" \
    source_dont_move=true \
    sink_dont_move=false \
    channels=2 \
    latency_msec=20
}

audio-stop() {
  local modules id

  modules=$(_audio_loopback_ids) || return 1

  if [[ -z "$modules" ]]; then
    echo "ℹ️ Loopback already inactive."
    return 0
  fi

  for id in ${(f)modules}; do
    pactl unload-module "$id" || return 1
  done

  echo "✅ Audio bridge stopped."
}

# =========================== WezTerm Startup Commands ==========================
# WezTerm passes a temporary environment variable indicating which
# commands should run after normal Zsh configuration loading.
#
# The initial development tab runs fastfetch followed by ls.
# Subsequent tabs, panes, and windows using config.default_prog run ls.
#
# Unset the variable before executing startup commands so that it
# is not inherited by child processes or subsequent Zsh sessions.
#
# Shells started independently of these WezTerm launch arguments
# retain their normal startup behavior.

case "${DOTFILES_WEZTERM_STARTUP:-}" in
    fastfetch)
        unset DOTFILES_WEZTERM_STARTUP
        fastfetch
        ls
        ;;
    ls)
        unset DOTFILES_WEZTERM_STARTUP
        ls
        ;;
esac
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^ WezTerm Startup Commands ^^^^^^^^^^^^^^^^^^^^^^^^^^

# ============================ Custom ls Using lsd ============================
alias ls='lsd --long'
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Custom ls Using lsd ^^^^^^^^^^^^^^^^^^^^^^^^^^^^

# ============================= ls After Every cd =============================
# Run ls after a successful directory change.
autoload -Uz add-zsh-hook

function ls-after-cd {
    print
    ls
}

add-zsh-hook chpwd ls-after-cd
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ ls After Every cd ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

# ================================== Starshp ==================================
# https://starship.rs/#zsh
# "Add the following to the end of ~/.zshrc"
Invoke-Expression (&starship init powershell)
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Starshp ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
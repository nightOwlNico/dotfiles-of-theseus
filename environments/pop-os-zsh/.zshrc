# Created by newuser for 5.8.1

eval "$(starship init zsh)"

alias windows='sudo efibootmgr -n 0000 && reboot'

# ====================================================================================================
# # alias audio='pactl load-module module-loopback source=alsa_input.usb-HiFimeDIY_SA9227_USB_Audio-01.iec958-stereo source_dont_move=true sink_dont_move=false channels=2 latency_msec=20'
# alias audio-status='wpctl status'
# audio() {
#     local source="alsa_input.usb-HiFimeDIY_SA9227_USB_Audio-01.iec958-stereo"

#     if ! pactl list short sources | grep -qF "$source"; then
#         echo "❌ S2 Digi source not detected."
#         return 1
#     fi

#     if pactl list short modules | grep -q "module-loopback.*$source"; then
#         echo "ℹ️ Loopback already active."
#         return 0
#     fi

#     pactl load-module module-loopback \
#         source="$source" \
#         source_dont_move=true \
#         sink_dont_move=false \
#         channels=2 \
#         latency_msec=20
# }

# audio-stop() {
#     local source="alsa_input.usb-HiFimeDIY_SA9227_USB_Audio-01.iec958-stereo"
#     local modules

#     modules=$(pactl list short modules | awk -v source="$source" \
#         '$2 == "module-loopback" && index($0, "source=" source " ") {print $1}')

#     if [[ -z "$modules" ]]; then
#         echo "ℹ️ Loopback already inactive."
#         return 0
#     fi

#     local id
#     for id in ${(f)modules}; do
#         pactl unload-module "$id" || return 1
#     done

#     echo "✅ Audio bridge stopped."
# }
# ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^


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
    ' <<< "$modules"
}

audio-start() {
    local sources modules

    sources=$(pactl list short sources) || return 1

    if ! awk -v source="$AUDIO_BRIDGE_SOURCE" '
        $2 == source { found = 1 }
        END { exit !found }
    ' <<< "$sources"; then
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
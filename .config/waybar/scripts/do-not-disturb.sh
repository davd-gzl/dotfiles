#!/bin/sh
set -eu

mode=do-not-disturb
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/mako
state_file=$state_dir/do-not-disturb

case "${1:-status}" in
    status)
        if ! modes=$(makoctl mode 2>/dev/null); then
            printf '%s\n' '{"text":"󰂚 ?","tooltip":"Notification service unavailable","class":"unavailable"}'
        elif printf '%s\n' "$modes" | grep -Fxq "$mode"; then
            printf '%s\n' '{"text":"󰂛 DND","tooltip":"Do Not Disturb is on. Click to resume desktop notifications.","class":"enabled"}'
        else
            printf '%s\n' '{"text":"󰂚","tooltip":"Do Not Disturb is off. Click to silence desktop notifications.","class":"disabled"}'
        fi
        ;;
    toggle)
        mkdir -p -- "$state_dir"
        exec 9>"$state_dir/do-not-disturb.lock"
        flock 9
        modes=$(makoctl mode -t "$mode")
        if printf '%s\n' "$modes" | grep -Fxq "$mode"; then
            touch -- "$state_file"
        else
            rm -f -- "$state_file"
        fi
        ;;
    restore)
        [ -f "$state_file" ] || exit 0
        gdbus wait --session --timeout 5 org.freedesktop.Notifications
        exec 9>"$state_dir/do-not-disturb.lock"
        flock 9
        if [ -f "$state_file" ]; then
            modes=$(makoctl mode)
            if ! printf '%s\n' "$modes" | grep -Fxq "$mode"; then
                makoctl mode -a "$mode" >/dev/null
            fi
        fi
        ;;
    *)
        printf '%s\n' 'Usage: do-not-disturb.sh [status|toggle|restore]' >&2
        exit 2
        ;;
esac

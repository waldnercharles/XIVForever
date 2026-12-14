#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd)
self="$here/import-xiv-music.sh"

if [ "$1" = "--window" ]; then
    shift
    window=1
elif [ ! -t 0 ]; then
    for terminal in konsole gnome-terminal xterm; do
        if command -v "$terminal" >/dev/null 2>&1; then
            if [ "$terminal" = gnome-terminal ]; then
                exec gnome-terminal -- "$self" --window "$@"
            fi
            exec "$terminal" -e "$self" --window "$@"
        fi
    done
fi

if command -v python3 >/dev/null 2>&1; then
    python3 "$here/files/music_import.py" "$@"
else
    echo "Python 3 isn't installed. Install it with your system's package manager, then run this again."
fi

if [ -n "$window" ]; then
    printf '\nPress Enter to close.'
    read -r _
fi

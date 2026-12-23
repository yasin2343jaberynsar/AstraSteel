#!/bin/sh
set -eu
cd "$(dirname "$0")"
for engine in ./.tools/Godot_v4.4.1-stable_linux.x86_64 godot4 godot; do
    if command -v "$engine" >/dev/null 2>&1; then
        exec "$engine" --path . "$@"
    fi
done
echo "Install Godot 4.4.1 for Linux or open project.godot in the Godot 4 editor." >&2
exit 1

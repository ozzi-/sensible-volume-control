#!/bin/sh
# sensible-volume-control - auto-installer for Sailfish OS
#
# Downloads apply.sh and restore.sh into ~/sensible-volume-control and runs
# apply.sh with root rights (devel-su). Run this from a terminal/Kim on the
# phone:
#
#     curl -Ls https://raw.githubusercontent.com/ozzi-/sensible-volume-control/main/install.sh | sh
#
# A Sailfish system update reverts the volume curve to stock; just run this
# one-liner again afterwards.

set -u

BASE="https://raw.githubusercontent.com/ozzi-/sensible-volume-control/main"
TARGET="${HOME}/sensible-volume-control"
FILES="apply.sh restore.sh"

if [ -z "${HOME:-}" ] || [ ! -d "${HOME}" ]; then
    echo "ERROR: no home directory - run this as a regular user in a terminal." >&2
    exit 1
fi

mkdir -p "$TARGET" || { echo "ERROR: cannot create $TARGET" >&2; exit 1; }

for f in $FILES; do
    if ! curl -fsSL "$BASE/$f" -o "$TARGET/$f"; then
        echo "ERROR: failed to download $f from $BASE" >&2
        exit 1
    fi
    chmod +x "$TARGET/$f"
    echo "  installed -> $TARGET/$f"
done

echo
if [ "$(id -u)" = "0" ]; then
    sh "$TARGET/apply.sh"
else
    echo "Running apply.sh as root (devel-su will ask for your root password):"
    devel-su sh "$TARGET/apply.sh"
fi

echo
echo "Done. REBOOT the phone for the new volume curve to take effect:  devel-su reboot"
echo "To restore the stock curve later:  devel-su sh $TARGET/restore.sh   (then reboot)"

#!/bin/sh
# sensible-volume-control - restore
#
# Restores the original pulseaudio mainvolume tables captured by apply.sh.
# Run as root:   devel-su sh /path/to/restore.sh
#
# After running, REBOOT the device for the original curve to take effect.

set -u

ROOT=/var/lib/nemo-pulseaudio-parameters
BACKUP=/opt/sfos-fine-volume-backup
LIST=/tmp/sfos-fine-volume-files.list

if [ "$(id -u)" != "0" ]; then
    echo "ERROR: must be run as root. Use:  devel-su sh $0"
    exit 1
fi

if [ ! -d "$BACKUP" ] || [ -z "$(ls -A "$BACKUP" 2>/dev/null)" ]; then
    echo "Nothing to restore: no backup found at $BACKUP"
    exit 0
fi

# Walk the backup tree, restoring every captured file to its original place.
find "$BACKUP" -type f | while IFS= read -r b; do
    rel=${b#"$BACKUP"}
    dest="$ROOT$rel"
    if [ -f "$dest" ]; then
        cp -a -- "$b" "$dest"
        echo "restored: $dest"
    fi
done

echo
echo "Originals restored. REBOOT the device for the stock curve to take effect."

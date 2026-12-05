#!/bin/sh
# sensible-volume-control
#
# Applies an Android-like (finer, quieter at the bottom) volume curve to
# all Sailfish OS audio outputs by rewriting the pulseaudio "mainvolume"
# tables read directly by the pulseaudio-modules-nemo-mainvolume daemon.
#
# These tables live in /var/lib/nemo-pulseaudio-parameters and are read by
# the pulseaudio process.  This script therefore makes a REAL filesystem
# change (not a Patchmanager overlay), which is the only mechanism that can
# affect media/ringtone/alarm playback volume.
#
# Run as root:   devel-su sh /path/to/this/script
#
# Safe: original files are backed up to /opt/sfos-fine-volume-backup before
# any change; run restore.sh to undo.

set -u

ROOT=/var/lib/nemo-pulseaudio-parameters
BACKUP=/opt/sfos-fine-volume-backup
LIST=/tmp/sfos-fine-volume-files.list

# Canonical media curve: 26 steps (0 = mute), first audible step = -44 dB,
# uniform ~1.84 dB per step up to 0 dB.  Applies identically to every output
# (speaker, wired headphones, line-out, Bluetooth A2DP/headset).
MEDIA_LINE='x-nemo.mainvolume.media = "0:-20000,1:-4416,2:-4232,3:-4048,4:-3864,5:-3680,6:-3496,7:-3312,8:-3128,9:-2944,10:-2760,11:-2576,12:-2392,13:-2208,14:-2024,15:-1840,16:-1656,17:-1472,18:-1288,19:-1104,20:-920,21:-736,22:-552,23:-368,24:-184,25:0"'

if [ "$(id -u)" != "0" ]; then
    echo "ERROR: must be run as root. Use:  devel-su sh $0"
    exit 1
fi

if [ ! -d "$ROOT" ]; then
    echo "ERROR: $ROOT not found (is pulseaudio-modules-nemo-mainvolume installed?)"
    exit 1
fi

# Collect every mainvolume data file to patch. These live in two layouts:
#   algs/mainvolume/<device>        (files named ihf, hp, bta2dp, ...)
#   modes/<mode>/mainvolume         (files named mainvolume)
find "$ROOT" -type f \( -path "*/algs/mainvolume/*" -o -name mainvolume \) > "$LIST"

if [ ! -s "$LIST" ]; then
    echo "ERROR: no mainvolume files found under $ROOT"
    exit 1
fi

changed=0
while IFS= read -r f; do
    rel=${f#"$ROOT"}
    b="$BACKUP$rel"
    # Back up the pristine file only once, so re-runs never clobber the
    # original and restore.sh always recovers the untouched version.
    if [ ! -e "$b" ]; then
        mkdir -p "$(dirname "$b")"
        cp -a -- "$f" "$b"
    fi
    if grep -Eq '^x-nemo\.mainvolume\.media[[:space:]]*=' "$f"; then
        # | as sed delimiter (the value contains / and :).
        sed -i "s|^x-nemo\\.mainvolume\\.media.*|$MEDIA_LINE|" "$f"
        changed=$((changed + 1))
    fi
    echo "patched: $f"
done < "$LIST"

echo
echo "Patched $changed mainvolume table(s)."
echo
echo "The pulseaudio daemon reads these files when it (re)initialises its"
echo "audio devices. REBOOT the device now for the new curve to take effect."

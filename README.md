# Sensible Volume Control (Sailfish OS)

A tiny, reversible root-toolkit that gives the Sailfish OS 2026 phone a
finer, quieter, Android-like volume curve.

**Problem:** the stock volume curve in `pulseaudio-modules-nemo-mainvolume` is
coarse and starts loud. On the built-in speaker the first *audible* step is
already −38 dB (~38 dB up from silence) and the low-end steps are ~6 dB apart,
so the quietest settings are loud and the jumps are jarring.

**Fix:** replace the `x-nemo.mainvolume.media` table in every output's
mainvolume config with a uniform 26-step curve that starts near-silent at
−44 dB and ramps in equal perceived steps to 0 dB — applied identically to
speaker, wired headphones, line-out, and Bluetooth.

```
media = 0:-20000,1:-4416,2:-4232,...,25:0     (1.84 dB per step)
```

## Quick install (Sailfish CLI)

Run this single line from a terminal on the phone. It fetches `apply.sh` and
`restore.sh`, then applies the volume curve as root (`devel-su` asks for your
root password):

```sh
curl -Ls https://raw.githubusercontent.com/ozzi-/sensible-volume-control/main/install.sh | sh
```

Then **reboot** the phone. To undo later:

```sh
devel-su sh ~/sensible-volume-control/restore.sh
devel-su reboot
```

If a Sailfish system update resets the curve to stock, just re-run the one-liner.

## Install via RPM

Prefer an RPM? A `noarch` package is attached to each [release]
(https://github.com/ozzi-/sensible-volume-control/releases). It does the work
automatically: installing it applies the curve, removing it restores the stock
tables (from `/opt/sfos-fine-volume-backup`). Copy it to the phone and:

```sh
devel-su rpm -Uvh --nodeps sensible-volume-control-1.1.0-1.noarch.rpm
devel-su reboot
```

Remove and restore stock anytime:

```sh
devel-su rpm -e sensible-volume-control
devel-su reboot
```

## Why not a Patchmanager web-catalog patch

Patchmanager ≥ 3.0 does **not** modify files on disk. It serves patched content
through a loader hook aimed at content loaded by the homescreen (QML/libraries),
and its `patch.json` format exposes no scripting and no daemon-restart hook.
The volume curve lives in `/var/lib/nemo-pulseaudio-parameters` data files read
**directly by the root `pulseaudio` daemon** — outside Patchmanager's reach.
That is why every existing "fine volume" patch only touches the ringtone QML and
none fix media. A real filesystem write (this toolkit) is the only mechanism
that works.

## Usage

1. Copy `apply.sh` (and, for convenience, `restore.sh`) to the phone.
2. Run as root:

   ```sh
   devel-su sh /path/to/apply.sh
   ```

3. **Reboot** the phone (pulseaudio reads these tables at device init).
4. To undo:

   ```sh
   devel-su sh /path/to/restore.sh
   ```

   then reboot.

## Safety

Original files are backed up to `/opt/sfos-fine-volume-backup` before any
change, and `restore.sh` recovers them. This is a real system modification —
understand it before running.

Only the `media` stream curve is modified; `call` and `voip` are left
untouched.

## System updates

The patched files are owned by the `droid-config-jp2601-pulseaudio-settings`
package and are ordinary (non-`%config`) data files. They cannot brick the
phone: during a Sailfish update the package's stock files simply overwrite our
edits, reverting the volume curve to stock. To re-apply afterwards, just run
`apply.sh` again (then reboot).

Note: because the backup is captured once per file, `restore.sh` restores the
original as it was **before** `apply.sh` ran last captured it — not any newer
stock default shipped by an update. If you ever want pristine post-update
stock, delete `/opt/sfos-fine-volume-backup` and re-run `apply.sh` to capture
fresh originals.

## License

MIT (`LICENSE`). Inspired by the Sailfish OS community threads on finer volume
control.

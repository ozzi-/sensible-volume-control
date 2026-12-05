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

Only the `media` stream curve is modified; `call` and `voip` are left untouched.

## License

MIT (`LICENSE`). Inspired by the Sailfish OS community threads on finer volume
control.

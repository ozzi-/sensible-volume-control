Name:           sensible-volume-control
Version:        1.1.0
Release:        1
Summary:        Finer, quieter, Android-like volume curve for Sailfish OS
License:        MIT
URL:            https://github.com/ozzi-/sensible-volume-control
Source0:        apply.sh
Source1:        restore.sh
BuildArch:      noarch

%description
Replaces the coarse pulseaudio Nemo "mainvolume" media tables with a uniform
26-step, Android-like curve (near-silent minimum, ~1.84 dB per step) on every
audio output (speaker, wired headphones, line-out, Bluetooth).

Installing this package applies the curve as root; removing it restores the
original tables from the backup it keeps in /opt/sfos-fine-volume-backup.
Reboot the phone after install or removal so pulseaudio reloads the tables.

Only the "media" stream is changed; "call" and "voip" are left untouched.

%prep
cp %{SOURCE0} apply.sh
cp %{SOURCE1} restore.sh

%install
mkdir -p %{buildroot}%{_datadir}/sensible-volume-control
install -m 0755 %{SOURCE0} %{buildroot}%{_datadir}/sensible-volume-control/apply.sh
install -m 0755 %{SOURCE1} %{buildroot}%{_datadir}/sensible-volume-control/restore.sh

%post
# Runs as root on install and upgrade. Backs up originals and writes the new
# media curve. Idempotent.
if [ -f %{_datadir}/sensible-volume-control/apply.sh ]; then
    sh %{_datadir}/sensible-volume-control/apply.sh >/dev/null 2>&1 || true
fi
exit 0

%preun
# On removal ($1 = 0) restore the original tables before the files are removed.
if [ "$1" = "0" ]; then
    if [ -f %{_datadir}/sensible-volume-control/restore.sh ]; then
        sh %{_datadir}/sensible-volume-control/restore.sh >/dev/null 2>&1 || true
    fi
fi
exit 0

%files
%{_datadir}/sensible-volume-control/apply.sh
%{_datadir}/sensible-volume-control/restore.sh

%changelog
* Sat Dec 05 2026 ozzi- <oz@oz-web.com> - 1.1.0-1
- Initial RPM packaging: install applies the curve, removal restores it.

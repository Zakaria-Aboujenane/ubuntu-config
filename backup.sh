#!/bin/bash
# Refresh the Ubuntu setup backup: bash ~/ubuntu-backup/backup.sh
set -e
B="$(cd "$(dirname "$0")" && pwd)"
cd "$B"
echo "Backing up to $B ..."

dconf dump / > dconf-settings.ini
apt-mark showmanual > apt-packages.txt
snap list | awk 'NR>1 {print $1, ($NF ~ /classic/ ? "--classic" : "")}' \
  | grep -vE '^(core|bare|gnome-|gtk-common|mesa-|snapd|firmware-updater|snap-store|desktop-security-center|prompting-client|kf5-|kde-)' > snap-packages.txt
gnome-extensions list --enabled > extensions.txt
rm -rf extensions && mkdir -p extensions
cp -r ~/.local/share/gnome-shell/extensions/* extensions/ 2>/dev/null || true

rm -f *.jpg *.jpeg *.png *.webp
W=$(gsettings get org.gnome.desktop.background picture-uri-dark | tr -d "'" | sed 's|file://||')
[ -f "$W" ] && cp "$W" .

tar czf dotfiles.tar.gz -C ~ $(cd ~; ls -d .bashrc .profile .gitconfig .config/gtk-3.0 .config/gtk-4.0 .config/monitors.xml .local/share/fonts .local/share/applications 2>/dev/null)
# SSH keys go in a separate archive that is never pushed to git (see .gitignore)
[ -d ~/.ssh ] && tar czf ssh-keys.tar.gz -C ~ .ssh

echo "Done: $(wc -l < apt-packages.txt) apt, $(wc -l < snap-packages.txt) snap, $(wc -l < extensions.txt) extensions."
echo "Now copy $B to a USB drive or cloud storage."

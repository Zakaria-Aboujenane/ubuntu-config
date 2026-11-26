#!/bin/bash
# Run on the fresh Ubuntu install: bash restore.sh
cd "$(dirname "$0")"
sudo apt update
xargs -a apt-packages.txt sudo apt install -y
while read -r name flag; do [ -n "$name" ] && sudo snap install $name $flag; done < snap-packages.txt
mkdir -p ~/.local/share/gnome-shell/extensions && cp -r extensions/* ~/.local/share/gnome-shell/extensions/ 2>/dev/null
tar xzf dotfiles.tar.gz -C ~
[ -f ssh-keys.tar.gz ] && tar xzf ssh-keys.tar.gz -C ~ && chmod 700 ~/.ssh
for f in *.jpg *.png *.jpeg *.webp; do [ -f "$f" ] && mkdir -p ~/Pictures && cp "$f" ~/Pictures/; done
dconf load / < dconf-settings.ini
echo "Done. Log out and back in to apply everything."

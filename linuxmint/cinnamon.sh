#!/bin/sh

set -e

# Updating package database
echo "Updating package database..."
sudo apt update

# Install Google Chrome
echo "Installing Google Chrome..."
mkdir -p $HOME/pkgtmp
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://dl.google.com/linux/linux_signing_key.pub | sudo gpg --dearmor -o /etc/apt/keyrings/google-chrome.gpg
echo "deb [arch=amd64,arm64 signed-by=/etc/apt/keyrings/google-chrome.gpg] http://dl.google.com/linux/chrome/deb/ stable main" | sudo tee /etc/apt/sources.list.d/google-chrome.list
sudo apt update
sudo apt install -y google-chrome-stable
cp /usr/share/applications/google-chrome.desktop $HOME/Desktop/google-chrome.desktop
chmod -R 755 $HOME/Desktop/
echo "Google Chrome Installed"

# Install Nextcloud Office
echo "Installing Nextcloud Office as Microsoft Office replacement..."
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://download.nextcloud.com/office/repo/nextcloud-office.asc -o /etc/apt/keyrings/nextcloud-office.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/nextcloud-office.asc] https://download.nextcloud.com/office/repo/deb stable main" | sudo tee /etc/apt/sources.list.d/nextcloud-office.list
sudo apt-get update
echo "ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true" | sudo debconf-set-selections
sudo apt-get install nextcloud-office-nextcloudoffice -y
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/pdf
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/vnd.openxmlformats-officedocument.wordprocessingml.document
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/msword
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/vnd.ms-word.document.macroEnabled.12
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/vnd.openxmlformats-officedocument.spreadsheetml.sheet
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/vnd.ms-excel
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/vnd.ms-excel.sheet.macroEnabled.12
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/vnd.ms-excel.sheet.binary.macroEnabled.12
xdg-mime default nextcloud-office-nextcloudoffice.desktop text/csv
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/vnd.openxmlformats-officedocument.presentationml.presentation
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/vnd.ms-powerpoint
xdg-mime default nextcloud-office-nextcloudoffice.desktop application/vnd.ms-powerpoint.presentation.macroEnabled.12
echo "Nextcloud Office Installed"

# Install spotify-client
echo "Installing Spotify Client..."
sudo apt-get install spotify-client -y
cp /usr/share/applications/spotify.desktop $HOME/Desktop/spotify.desktop
chmod -R 755 $HOME/Desktop/
echo "Spotify Client Installed"

# Add mozilla repos
sudo install -d -m 0755 /etc/apt/keyrings
sudo apt install wget
wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- | sudo tee /etc/apt/keyrings/packages.mozilla.org.asc > /dev/null
cat <<EOF | sudo tee /etc/apt/sources.list.d/mozilla.sources
Types: deb
URIs: https://packages.mozilla.org/apt
Suites: mozilla thunderbird-deb
Components: main
Signed-By: /etc/apt/keyrings/packages.mozilla.org.asc
EOF

# Install VLC, UFW, GUFW, systemd-resolved, ttf-mscorefonts firefox
echo "Installing System Tools..."
echo "Installing VLC..."
echo "Installing Microsoft fonts..."
echo "Updating Mozilla Firefox..."
sudo apt install vlc gnome-snapshot resources ptyxis gnome-clocks winbind flatpak firefox software-properties-common software-properties-gtk yaru-cinnamon-theme-gtk yaru-cinnamon-theme-icon ubuntucinnamon-wallpapers yaru-theme-sound gnome-sound-recorder -y
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
xdg-mime default vlc.desktop video/mp4
xdg-mime default vlc.desktop video/x-matroska
xdg-mime default vlc.desktop audio/mpeg
xdg-mime default vlc.desktop video/hevc
xdg-mime default vlc.desktop video/webm
# set ptyxis as default terminal emulator for Cinnamon and MATE
gsettings set org.cinnamon.desktop.default-applications.terminal exec "ptyxis --new-window -d "
gsettings set org.mate.applications-terminal exec "ptyxis --new-window -d "
gsettings set org.gnome.Ptyxis restore-session false
cp /usr/share/applications/vlc.desktop $HOME/Desktop/vlc.desktop
cp /usr/share/applications/firefox.desktop $HOME/Desktop/firefox.desktop
chmod -R 755 $HOME/Desktop/
echo "System Tools Installed"

# Enable UFW, Profile default, Deny incoming, Allow outgoing
echo "Updating Firewall..."
sudo apt install ufw gufw -y
echo "Enabling Firewall..."
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
sudo ufw status verbose

# Enable DNS-Over-TLS with systemd-resolved, Primary server is cloudflare and secondary is google
echo "Updating systemd-resolved..."
sudo apt install systemd-resolved -y
echo "Enabling Encrypted DNS..."
sudo tee -a /etc/systemd/resolved.conf > /dev/null <<EOF
DNS=1.1.1.1#cloudflare-dns.com
FallbackDNS=45.90.28.0#dns.nextdns.io
DNSOverTLS=yes
Domains=~.
ReadEtcHosts=yes
EOF

sudo systemctl enable systemd-resolved 
sudo systemctl restart systemd-resolved

# Enable zram with zstd compression algorithm
echo "Installing systemd-zram-generator ..."
sudo apt install systemd-zram-generator -y
echo "Enabling zram..."
[ -f /etc/systemd/zram-generator.conf ] && sudo rm /etc/systemd/zram-generator.conf
sudo tee -a /etc/systemd/zram-generator.conf > /dev/null <<EOF
[zram0]
zram-size = min(ram, 16384)
compression-algorithm = zstd
EOF

sudo tee -a /etc/sysctl.d/99-vm-zram-parameters.conf > /dev/null <<EOF
vm.swappiness = 100
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 62
vm.page-cluster = 0
EOF

sudo sysctl --system > /dev/null
sudo systemctl restart systemd-zram-setup@zram0.service

## Disable apt Pager at Debian 13 or Ubuntu 26.04
echo 'Binary::apt::Pager "false";' | sudo tee -a  /etc/apt/apt.conf.d/99nopager

# Done Process
echo "Welcome to Linux Mint!"
#!/usr/bin/env bash

if [[ "$(awk '$5=="/" {print $1}' 2>/dev/null </proc/1/mountinfo)" != "$(awk '$5=="/" {print $1}' 2>/dev/null </proc/$$/mountinfo)" ]] || [[ "$HOME" == '/data/data/com.termux/files/home' ]] || [[ "${PREFIX:-}" == '/data/data/com.termux/files/usr' ]] || [[ $(uname -m) != "x86_64" && $(uname -m) != "amd64" ]]; then
  return
fi

clean_disk() {
  sudo journalctl --vacuum-time=7d
  sudo systemd-tmpfiles --clean
  rm -rf ~/.cache/*
  sudo DEBIAN_FRONTEND=noninteractive apt autoremove -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
  sudo apt clean
  sudo apt autoclean
  flatpak uninstall --unused -y || true
  echo y | brew autoremove
  brew cleanup
  uv cache clean
  conda clean --index-cache -y
  local cleaners=(
    "android_studio.gradle_cache"
    "android_studio.ide_cache"
    "android_studio.logs"
    "audacious.cache"
    "audacious.log"
    "audacious.mru"
    "bash.history"
    "bash.tmp"
    "brave.cache"
    "brave.crash_reports"
    "firefox.cache"
    "firefox.crash_reports"
    "gimp.tmp"
    "gnome.run"
    "gnome.search_history"
    "gwenview.recent_documents"
    "java.cache"
    "kde.cache"
    "kde.recent_documents"
    "kde.tmp"
    "octave.history"
    "python.history"
    "sqlite3.history"
    "system.cache"
    "system.localizations"
    "system.recent_documents"
    "system.rotated_logs"
    "thumbnails.cache"
    "thunderbird.cache"
    "vim.history"
    "vlc.memory_dump"
    "vlc.mru"
    "vscode.backup"
    "vscode.cache"
    "vscode.logs"
    "wine.tmp"
    "winetricks.temporary_files"
    "x11.debug_logs"
    "zsh.history"
  )
  for c in "${cleaners[@]}"; do
    bleachbit -c "$c" || true
    sudo bleachbit -c "$c" || true
  done
}

dsp() {
  docker system prune -a -f "$@"
}

update_config() {
  update_vim_config
  update_nvim_config
  update_lizzieyzy_config
  update_cutechess_config
  update_sylvan_config
}

update_tools() {
  (
    cd ~ || exit
    source /etc/os-release
    # shellcheck disable=2155
    export UBUNTU_VERSION_ID=$(
      if grep -q '^NAME="Linux Mint"' /etc/os-release; then
        inxi -Sx | awk -F': ' '/base/{print $2}' | awk '{print $2}'
      else
        . /etc/os-release
        echo "$VERSION_ID"
      fi
    )
    wget --tries=100 --retry-connrefused --waitretry=5 -O linux.html https://www.bleachbit.org/download/linux
    url=$(cat linux.html | grep "_all_ubuntu${UBUNTU_VERSION_ID/./}\.deb" | sed 's/^.*href="//' | sed "s/_all_ubuntu${UBUNTU_VERSION_ID/./}\.deb.*$/_all_ubuntu${UBUNTU_VERSION_ID/./}\.deb/" | head -n1)
    rm linux.html*
    wget --tries=100 --retry-connrefused --waitretry=5 "$url"
    # shellcheck disable=2001
    deb=$(echo "$url" | sed 's|https://download.bleachbit.org/get/||')
    sudo DEBIAN_FRONTEND=noninteractive apt install "./$deb" -y -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
    rm "$deb"*
    gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' yt-dlp/yt-dlp yt-dlp
    chmod +x yt-dlp
    mv yt-dlp ~/.local/bin/
    sudo rm -f /usr/local/bin/apktool || true
    wget https://raw.githubusercontent.com/iBotPeaches/Apktool/master/scripts/linux/apktool
    chmod +x apktool
    sudo mv apktool /usr/local/bin/
    sudo rm -f /usr/local/bin/apktool_*.jar || true
    gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' iBotPeaches/Apktool 'apktool_*.jar'
    chmod +x apktool_*.jar
    sudo mv apktool_*.jar /usr/local/bin/
    rm -r ~/jadx
    mkdir jadx
    cd jadx || exit
    gh_release -r -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' skylot/jadx 'jadx-[0-9\.]*\.zip'
    unzip jadx*.zip
    rm jadx*.zip
    chmod +x bin/jadx
    chmod +x bin/jadx-gui
    cd ~ || exit
    rm -f ~/.local/bin/rclone
    gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' gulp79/rclone-extra rclone-linux-amd64.zip
    unzip rclone-linux-amd64.zip
    rm rclone-linux-amd64.zip*
    mv rclone ~/.local/bin/
    rm ~/.local/bin/bnkextr
    gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' Willie169/bnkextr bnkextr-linux-glibc-x86_64.zip
    unzip bnkextr-linux-glibc-x86_64.zip
    rm bnkextr-linux-glibc-x86_64.zip*
    mv bnkextr ~/.local/bin/
    gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' rustdesk/rustdesk 'rustdesk-*-x86_64.deb'
    sudo DEBIAN_FRONTEND=noninteractive apt install ./rustdesk-*-x86_64.deb -y -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
    rm rustdesk-*-x86_64.deb*
    rm -f ~/.local/bin/adb
    rm -f ~/.local/bin/scrcpy
    gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' Willie169/scrcpy-6007-workaround 'scrcpy-linux-x86_64-*.tar.gz'
    tar -xzf scrcpy-linux-x86_64-*.tar.gz
    mv scrcpy-linux-x86_64-*/adb ~/.local/bin/
    mv scrcpy-linux-x86_64-*/scrcpy ~/.local/bin/
    rm -r scrcpy-linux-x86_64-*
    gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' TheAssassin/AppImageLauncher 'appimagelauncher_*-*.*_amd64.deb'
    sudo DEBIAN_FRONTEND=noninteractive apt install ./appimagelauncher_*-*.*_amd64.deb -y -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
    rm appimagelauncher_*-*.*_amd64.deb*
    kiwix-zim-updater -d ~/kiwix-zims
    rm download.log
    update_config
    update_nvim_config_full
  )
}

update_pied() {
  (
    cd ~ || exit
    gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' Elleo/pied com.mikeasoft.pied.flatpak
    sudo flatpak install com.mikeasoft.pied.flatpak -y || true
    rm com.mikeasoft.pied.flatpak*
  )
}

_apt_pre() {
  sudo apt update
}

_apt_upgrade() {
  sudo DEBIAN_FRONTEND=noninteractive apt upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
}

_apt_post() {
  sudo DEBIAN_FRONTEND=noninteractive apt autoremove -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
  sudo apt install -f -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
  sudo DEBIAN_FRONTEND=noninteractive apt autoremove -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
  sudo apt clean
  sudo apt autoclean
}

update_apt() {
  _apt_pre
  _apt_upgrade
  _apt_post
}

_update_pm() {
  flatpak update -y || true
  flatpak uninstall --unused -y || true
  sudo snap refresh || true
  brew update
  echo y | brew upgrade
  echo y | brew autoremove
  brew cleanup
  uv self update
  uv tool upgrade --all
  conda update -n base -c conda-forge conda -y
  npm i -g npm
  npm update -g
}

update_pm() {
  update_apt
  _update_pm
}

_update_drivers() {
  echo y | sudo ubuntu-drivers install && sudo apt install -f -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite" || true
  echo y | sudo ubuntu-drivers install && sudo apt install -f -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite" || true
  echo y | sudo ubuntu-drivers install && sudo apt install -f -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite" || true
  echo y | sudo ubuntu-drivers autoinstall && sudo apt install -f -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite" || true
  echo y | sudo ubuntu-drivers autoinstall && sudo apt install -f -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite" || true
  echo y | sudo ubuntu-drivers autoinstall && sudo apt install -f -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite" || true
}

update_drivers() {
  _apt_pre
  _update_drivers
  _apt_post
}

update_all() {
  update_bashrc
  source ~/.bashrc
  _apt_pre
  _update_drivers
  _apt_upgrade
  _apt_post
  _update_pm
  update_latex
  update_tools
  update_pied
}

bind_waydroid() {
  (
    sudo mkdir -p /mnt/waydroid
    sudo bindfs --mirror="$(id -u)" "$HOME"/.local/share/waydroid/data/media/0 /mnt/waydroid
  )
}

dns_down() {
  sudo tee /etc/systemd/resolved.conf.d/resolved.conf >/dev/null <<'EOF'
[Resolve]
DNS=127.0.0.1
EOF
  sudo systemctl restart systemd-resolved
}

dns_up() {
  sudo tee /etc/systemd/resolved.conf.d/resolved.conf >/dev/null <<'EOF'
[Resolve]
DNS=127.0.0.1
FallbackDNS=1.1.1.1:53 1.0.0.1:53 2606:4700:4700::1111:53 2606:4700:4700::1001:53 94.140.14.140:53 94.140.14.141:53 2a10:50c0::1:ff:53 2a10:50c0::2:ff:53
Domains=~.
EOF
  sudo systemctl restart systemd-resolved
}

snapper_rm_all() {
  local cmd=(sudo snapper)
  if [ "$#" -ne 0 ]; then
    cmd+=(-c "$1")
  fi
  "${cmd[@]}" list |
    awk '$1 != 0 && $1 ~ /^[0-9]+$/ {print $1}' |
    while read -r i; do
      "${cmd[@]}" rm "$i"
    done
}

prime-run() {
  __NV_PRIME_RENDER_OFFLOAD=1 \
    __GLX_VENDOR_LIBRARY_NAME=nvidia \
    __VK_LAYER_NV_optimus=NVIDIA_only \
    "$@"
}

slns() {
  (sleep "${1:-10}" && nvidia-smi) &
}

fff() {
  sudo systemctl restart firefox-apparmor
}

sptm() {
  sudo partitionmanager "$@"
}

i2pt() {
  sudo systemctl start i2p
}

i2pp() {
  sudo systemctl stop i2p
}

lpor() {
  lp -o outputorder=reverse "$@"
}

default_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/default_torrc
}

jp_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/jp_torrc
}

us_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/us_torrc
}

eu_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/eu_torrc
}

tw_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/tw_torrc
}

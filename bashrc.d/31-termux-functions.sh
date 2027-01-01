#!/usr/bin/env bash

if [[ "$HOME" != '/data/data/com.termux/files/home' ]] && [[ "${PREFIX:-}" != '/data/data/com.termux/files/usr' ]]; then
  return
fi

cyberchef() {
  (
    local port="${1:-8081}"
    sed -Ei "s/(listen[ \t]+)[0-9]*;/\1${port};/" "$PREFIX"/var/lib/proot-distro/containers/cyberchef/rootfs/etc/nginx/conf.d/default.conf
    proot-distro run cyberchef
    sed -Ei "s/(listen[ \t]+)[0-9]*;/\18081;/" "$PREFIX"/var/lib/proot-distro/containers/cyberchef/rootfs/etc/nginx/conf.d/default.conf
  )
}

stirlingpdf() {
  (
    local port="${1:-9000}"
    echo -e "server:\n  port: $port" | tee "$PREFIX"/var/lib/proot-distro/containers/stirling-pdf/rootfs/configs/custom_settings.yml >/dev/null
    proot-distro run stirling-pdf -e SECURITY_ENABLELOGIN=false -e LANGS=en_GB
    echo -e "server:\n  port: 9000" | tee "$PREFIX"/var/lib/proot-distro/containers/stirling-pdf/rootfs/configs/custom_settings.yml >/dev/null
  )
}

clean_disk() {
  rm -rf ~/.cache/*
  DEBIAN_FRONTEND=noninteractive apt autoremove -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
  apt clean
  apt autoclean
  uv cache clean
  proot-distro clear-cache || true
}

update_config() {
  update_vim_config
  update_nvim_config
}

update_tools() {
  (
    cd ~ || exit
    ARCH=$(uname -m)
    if apt-mark showhold | grep -Fxq scrcpy; then
      gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' Willie169/scrcpy-6007-workaround-termux 'scrcpy_*.deb'
      DEBIAN_FRONTEND=noninteractive apt install --reinstall ./scrcpy_*.deb -y -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
      apt-mark hold scrcpy
      rm scrcpy_*.deb*
    fi
    if [ -f ~/.local/bin/yt-dlp ]; then
      rm -f /.local/bin/yt-dlp
      gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' yt-dlp/yt-dlp yt-dlp
      chmod +x yt-dlp
      mv yt-dlp ~/.local/bin/
    fi
    if [ -f ~/.local/bin/rclone ]; then
      rm -f ~/.local/bin/rclone
      gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' gulp79/rclone-extra rclone-android-all.zip
      unzip rclone-android-all.zip
      rm rclone-android-all.zip*
      if [[ "$ARCH" == "x86_64" || "$ARCH" == "amd64" ]]; then
        rm rclone-android-386
        mv rclone-android-amd64 rclone
        rm rclone-android-arm
        rm rclone-android-arm64
      elif [[ "$ARCH" =~ ^i[3-6]86$ ]]; then
        mv rclone-android-386 rclone
        rm rclone-android-amd64
        rm rclone-android-arm
        rm rclone-android-arm64
      elif [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
        rm rclone-android-386
        rm rclone-android-amd64
        rm rclone-android-arm
        mv rclone-android-arm64 rclone
      elif [[ "$ARCH" == arm* ]]; then
        rm rclone-android-386
        rm rclone-android-amd64
        mv rclone-android-arm rclone
        rm rclone-android-arm64
      else
        rm rclone-android-386
        rm rclone-android-amd64
        rm rclone-android-arm
        mv rm rclone-android-arm64 rclone
      fi
      mv rclone ~/.local/bin/
    fi
    if [ -f ~/.local/bin/bnkextr ]; then
      rm ~/.local/bin/bnkextr
      if [[ "$ARCH" == "x86_64" ]]; then
        gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' Willie169/bnkextr bnkextr-android-x86_64.zip
        unzip bnkextr-android-x86_64.zip
        rm bnkextr-android-x86_64.zip*
        mv bnkextr ~/.local/bin/
      elif [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
        gh_release -w --wget_option '--tries=100 --retry-connrefused --waitretry=5' Willie169/bnkextr bnkextr-android-aarch64.zip
        unzip bnkextr-android-aarch64.zip
        rm bnkextr-android-aarch64.zip*
        mv bnkextr ~/.local/bin/
      fi
    fi
    update_config
    update_nvim_config_full
  )
}

update_apt() {
  pkg update
  DEBIAN_FRONTEND=noninteractive apt upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
  DEBIAN_FRONTEND=noninteractive apt autoremove -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
  DEBIAN_FRONTEND=noninteractive apt install -f -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
  DEBIAN_FRONTEND=noninteractive apt autoremove -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" -o Dpkg::Options::="--force-overwrite"
  apt clean
  apt autoclean
}

_update_pm() {
  uv tool upgrade --all
  npm update -g
}

update_pm() {
  update_apt
  _update_pm
}

update_all() {
  update_bashrc
  source ~/.bashrc
  update_pm
  update_tools
}

pdc() {
  # shellcheck disable=2164
  if [ "$#" -eq 0 ]; then
    cd "/data/data/com.termux/files/usr/var/lib/proot-distro/containers"
  else
    cd "/data/data/com.termux/files/usr/var/lib/proot-distro/containers/$1/rootfs/root" >/dev/null || cd "/data/data/com.termux/files/usr/var/lib/proot-distro/containers/$1"
  fi
}

pdi() {
  cmd=(proot-distro login "$1" --redirect-ports --isolated --shared-tmp)
  shift
  args=("$@")
  bind=(
    "/apex"
    "/data/app"
    "/data/dalvik-cache"
    "/data/misc/apexdata/com.android.art/dalvik-cache"
    "/linkerconfig/com.android.art/ld.config.txt"
    "/linkerconfig/ld.config.txt"
    "/odm"
    "/plat_property_contexts"
    "/product"
    "/property_contexts"
    "/system"
    "/system_ext"
    "/vendor"
    "/data/data/com.termux/files/usr/bin"
    "/data/data/com.termux/files/usr/libexec"
    "/data/data/com.termux/files/usr/lib"
  )
  for item in "${bind[@]}"; do
    # shellcheck disable=2086
    set -- $item
    first=$1
    second=$2
    [[ -e "$first" ]] || continue
    if [[ $# -ge 2 ]]; then
      cmd+=(--bind "$first:$second")
    else
      cmd+=(--bind "$first")
    fi
  done
  cmd+=("${args[@]}")
  "${cmd[@]}"
}

pdl() {
  cmd=(proot-distro login "$1" --redirect-ports --isolated --shared-tmp)
  shift
  args=("$@")
  bind=(
    "/apex"
    "/data/app"
    "/data/dalvik-cache"
    "/data/misc/apexdata/com.android.art/dalvik-cache"
    "/linkerconfig/com.android.art/ld.config.txt"
    "/linkerconfig/ld.config.txt"
    "/odm"
    "/plat_property_contexts"
    "/product"
    "/property_contexts"
    "/system"
    "/system_ext"
    "/vendor"
    "/data/data/com.termux/files/usr/bin"
    "/data/data/com.termux/files/usr/libexec"
    "/data/data/com.termux/files/usr/lib"
    "/data/data/com.termux/files/home/shared	/root/shared"
  )
  for item in "${bind[@]}"; do
    # shellcheck disable=2086
    set -- $item
    first=$1
    second=$2
    [[ -e "$first" ]] || continue
    if [[ $# -ge 2 ]]; then
      cmd+=(--bind "$first:$second")
    else
      cmd+=(--bind "$first")
    fi
  done
  cmd+=("${args[@]}")
  "${cmd[@]}"
}

pds() {
  # shellcheck disable=2155
  local cwd=$(realpath -- "$PWD")
  if [[ "$cwd" == "$HOME"/shared/* ]]; then
    local sd="${cwd#"$HOME"/shared/}"
    pdl "$1" -w "/root/shared/$sd" "${@:2}"
  else
    pdl "$1" -w "/root/shared" "${@:2}"
  fi
}

pdt() {
  # shellcheck disable=2155
  local cwd=$(realpath -- "$PWD")
  if [[ "$cwd" == "$HOME"/shared/tmp/* ]]; then
    local sd="${cwd#"$HOME"/shared/tmp/}"
    pdl "$1" -w "/root/shared/tmp/$sd" "${@:2}"
  else
    pdl "$1" -w "/root/shared/tmp" "${@:2}"
  fi
}

pdp() {
  # shellcheck disable=2155
  local cwd=$(realpath -- "$PWD")
  if [[ "$cwd" == "$HOME"/shared/ptmp/* ]]; then
    local sd="${cwd#"$HOME"/shared/ptmp/}"
    pdl "$1" -w "/root/shared/ptmp/$sd" "${@:2}"
  else
    pdl "$1" -w "/root/shared/ptmp" "${@:2}"
  fi
}

pdr() {
  cmd=(proot-distro run "$1" --redirect-ports --isolated --shared-tmp)
  shift
  args=("$@")
  bind=(
    "/apex"
    "/data/app"
    "/data/dalvik-cache"
    "/data/misc/apexdata/com.android.art/dalvik-cache"
    "/linkerconfig/com.android.art/ld.config.txt"
    "/linkerconfig/ld.config.txt"
    "/odm"
    "/plat_property_contexts"
    "/product"
    "/property_contexts"
    "/system"
    "/system_ext"
    "/vendor"
    "/data/data/com.termux/files/usr/bin"
    "/data/data/com.termux/files/usr/libexec"
    "/data/data/com.termux/files/usr/lib"
    "/data/data/com.termux/files/home/shared	/root/shared"
  )
  for item in "${bind[@]}"; do
    # shellcheck disable=2086
    set -- $item
    first=$1
    second=$2
    [[ -e "$first" ]] || continue
    if [[ $# -ge 2 ]]; then
      cmd+=(--bind "$first:$second")
    else
      cmd+=(--bind "$first")
    fi
  done
  cmd+=("${args[@]}")
  "${cmd[@]}"
}

tx11() {
  termux-x11 "$@"
}

nxfce() {
  export GALLIUM_DRIVER=virpipe
  export MESA_GL_VERSION_OVERRIDE=4.0
  dbus-launch --exit-with-session xfce4-session >/dev/null 2>&1
}

dxfce() {
  export DISPLAY="${1:-0}"
  nxfce
}

zxfce() {
  dxfce :0
}

fxfce() {
  dxfce :1
}

xxfce() {
  export DISPLAY="${1:-:0}"
  termux-x11 "${1:-:0}" -xstartup "dbus-launch --exit-with-session xfce4-session"
}

default_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/default_torrc --GeoIPFile /data/data/com.termux/files/usr/share/tor/geoip --GeoIPv6File /data/data/com.termux/files/usr/share/tor/geoip6
}

jp_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/jp_torrc --GeoIPFile /data/data/com.termux/files/usr/share/tor/geoip --GeoIPv6File /data/data/com.termux/files/usr/share/tor/geoip6
}

us_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/us_torrc --GeoIPFile /data/data/com.termux/files/usr/share/tor/geoip --GeoIPv6File /data/data/com.termux/files/usr/share/tor/geoip6
}

eu_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/eu_torrc --GeoIPFile /data/data/com.termux/files/usr/share/tor/geoip --GeoIPv6File /data/data/com.termux/files/usr/share/tor/geoip6
}

tw_tor() {
  tor -f "$HOME"/.bashrc.d/torrc.d/tw_torrc --GeoIPFile /data/data/com.termux/files/usr/share/tor/geoip --GeoIPv6File /data/data/com.termux/files/usr/share/tor/geoip6
}

rclone_phone() {
  rclone sync --dry-run phone:"$1" phone_backup:"$1" "${@:2}"
}

rclone_phone_real() {
  rclone sync phone:"$1" phone_backup:"$1" "${@:2}"
}

rclone_documents() {
  rclone sync --dry-run phone:Documents/"$1" phone_backup:Documents/"$1" "${@:2}"
}

rclone_documents_real() {
  rclone sync phone:Documents/"$1" phone_backup:Documents/"$1" "${@:2}"
}

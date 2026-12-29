#!/usr/bin/env bash

if [[ "$HOME" == '/data/data/com.termux/files/home' ]] || [[ "${PREFIX:-}" == '/data/data/com.termux/files/usr' ]]; then
  export IS_TERMUX=1
  export UV_LINK_MODE=copy
  export TMPDIR="$PREFIX/tmp"
  export USR_DIR="$PREFIX"
  export ETC_DIR="$PREFIX/etc"
  export PROOT_NO_SECCOMP=1
  export PROOT_DISTRO_CONTAINERS="$USR_DIR/var/lib/proot-distro/containers"
  export PDC="$PROOT_DISTRO_CONTAINERS"
  export EMU="/storage/emulated/0"
  export DOW="/storage/emulated/0/Download"
  export DOC="/storage/emulated/0/Documents"
  export SCR="/storage/emulated/0/Scripts"
  export JAVA_HOME="$USR_DIR/lib/jvm/java-21-openjdk"
  export ANDROID_HOME="$HOME/Android/Sdk"
  # shellcheck disable=2155
  export ANDROID_NDK_HOME="$HOME/Android/Sdk/ndk/$(find "${HOME}/Android/Sdk/ndk" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort | tail -n 1)"
  export ANDROID_NDK_TOOLCHAINS="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-aarch64"
else
  export IS_TERMUX=0
  export TMPDIR="/tmp"
  export USR_DIR="/usr"
  export ETC_DIR="/etc"
  export ANDROID_HOME="$HOME/Android/Sdk"
fi
if [ "$EUID" -eq 0 ]; then
  export IS_ROOT=1
else
  export IS_ROOT=0
fi
# shellcheck disable=2155
export ARCH=$(uname -m)
if [ "$IS_TERMUX" -eq 0 ]; then
  if [[ "$ARCH" == "x86_64" || "$ARCH" == "amd64" ]]; then
    export JAVA_HOME="/usr/lib/jvm/java-21-openjdk-amd64"
    export LD_LIBRARY_PATH="/usr/local/cuda-13.9/lib64:/usr/local/cuda-13.8/lib64:/usr/local/cuda-13.7/lib64:/usr/local/cuda-13.6/lib64:/usr/local/cuda-13.5/lib64:/usr/local/cuda-13.4/lib64:/usr/local/cuda-13.3/lib64:/usr/local/cuda-13.2/lib64:/usr/local/cuda-13.1/lib64:/usr/local/cuda-13.0/lib64:${LD_LIBRARY_PATH:-}"
  else
    export JAVA_HOME="/usr/lib/jvm/java-21-openjdk-arm64"
  fi
fi
if [[ "$(awk '$5=="/" {print $1}' 2>/dev/null </proc/1/mountinfo)" != "$(awk '$5=="/" {print $1}' 2>/dev/null </proc/$$/mountinfo)" ]]; then
  export IS_CONTAINER=1
else
  export IS_CONTAINER=0
fi
if [ "$IS_TERMUX" -eq 0 ] && [ "$IS_CONTAINER" -eq 1 ]; then
  export LANG=en_US.UTF-8
  export LC_CTYPE=en_US.UTF-8
  export LC_ALL=en_US.UTF-8
  export PULSE_SERVER=127.0.0.1
  export GALLIUM_DRIVER=virpipe
  export MESA_GL_VERSION_OVERRIDE=4.0
fi
export VISUAL=nvim
export EDITOR="$VISUAL"
export SHD="$HOME/shared"
export GTK_USE_PORTAL=1
export GOPROXY='direct'
export GOROOT="$USR_DIR/lib/go"
export GOPATH="$HOME/go"
export GOSUMDB="sum.golang.org"
export HOMEBREW_PREFIX="/home/linuxbrew/.linuxbrew"
export HOMEBREW_CELLAR="/home/linuxbrew/.linuxbrew/Cellar"
export HOMEBREW_REPOSITORY="/home/linuxbrew/.linuxbrew/Homebrew"
export INFOPATH="/home/linuxbrew/.linuxbrew/share/info:${INFOPATH:-}"
export HOMEBREW_UPDATE_TO_TAG=1
export HOMEBREW_AUTO_UPDATE_SECS=86400
export HOMEBREW_TAPS='/home/linuxbrew/.linuxbrew/Homebrew/Library/Taps'
export DLFLAGS='-A'
export HTEXM="$HOME/texmf/tex/latex"
export LTKIT="$HTEXM/LaTeX-ToolKit"
export PATCH="$HTEXM/physics-patch"
export WAYDROID_ROOT="$HOME/.local/share/waydroid"
export WAYDROID_HOME="$HOME/.local/share/waydroid/data/media/0"
export MINETEST="$HOME/.var/app/org.luanti.luanti/.minetest"
export BOTTLES="$HOME/.var/app/com.usebottles.bottles/data/bottles"
export MINETEST="$HOME/.var/app/org.luanti.luanti/.minetest"
export GLAB_NO_PROMPT=1
export ANDROID_SDK_ROOT="$ANDROID_HOME"
unset SSH_ASKPASS
unset SSH_ASKPASS_REQUIRE
unset GIT_ASKPASS
export PATH="$HOME/shizuku:$HOME/jadx/bin:$HOME/rar:$GOPATH/bin:$HOME/.cargo/bin:$JAVA_HOME/bin:$HOME/eclipse.jdt.ls/bin:$HOME/ktlsp/server/bin:$HOME/.opencode/bin:$HOME/KataGo/cpp:$HOME/Sylvan/projects/gui:$HOME/Sylvan/projects/cli:/opt/TurboVNC/bin:$HOME/intelFPGA/20.1/modelsim_ase/bin:/opt/Binance:$USR_DIR/local/cuda/bin:$HOME/.local/share/flatpak/exports/bin:/var/lib/flatpak/exports/bin:$HOME/.local/bin:$HOME/.local/sbin:$HOME/Applications:$GOROOT/bin:$USR_DIR/local/bin:$USR_DIR/local/sbin:$USR_DIR/bin:$USR_DIR/sbin:/bin:$USR_DIR/local/games:$USR_DIR/games:/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin:/sbin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:/system/bin:/snap/bin"
[ -n "${ANDROID_NDK_HOME:-}" ] && export PATH="$PATH:$ANDROID_NDK_HOME" || true
[ -n "${ANDROID_NDK_TOOLCHAINS:-}" ] && export PATH="$PATH:$ANDROID_NDK_TOOLCHAINS/bin" || true
[ -r "$HOME/.nvm" ] && export NVM_DIR="$HOME/.nvm" || true
[ -r "$HOME/conda" ] && export MAMBA_ROOT_PREFIX="$HOME/conda" || true

## bashrc

`.bashrc` of Ubuntu AMD, Ubuntu/Debian ARM proot, and Termux.

### Supported Environments

- Ubuntu derivatives AMD64: designed for Ubuntu derivatives for my [**ubuntu-setup**](https://github.com/Willie169/ubuntu-setup) repo.
- Ubuntu or Debian ARM proot-distro: designed for Ubuntu and Debian proot-distro in Termux for my [**termux-sh**](https://github.com/Willie169/termux-sh) repo.
- Termux: designed for Termux for my [**termux-sh**](https://github.com/Willie169/termux-sh) repo.
- [`bashrc.d/30-shared-functions.sh`](bashrc.d/30-shared-functions.sh): This contains general-purpose functions, may be compatible with many Linux environments, and is also used in the scripts of my other repos such as [**nvim-config**](https://github.com/Willie169/nvim-config) and [**termux-android-sdk-ndk**](https://github.com/Willie169/termux-android-sdk-ndk).

### Customization

If it exists, `~/.bashrc.prepend` will be sourced before and `~/.bashrc.overrides` will be sourced after.

### Installation

Existing `~/.bashrc` and `~/.bashrc.d` will be deleted. `git` is required.

```
rm -rf ~/.bashrc ~/.bashrc.d
git clone --depth=1 https://github.com/Willie169/bashrc ~/.bashrc.d
ln -sf "$HOME/.bashrc.d/bashrc.d/bashrc" "$HOME/.bashrc"
```

`source ~/.bashrc` to make it take effect in current shell.

### Update

```
source ~/.bashrc
update_bashrc
```

`source ~/.bashrc` to make it take effect in current shell.

### License

This repository is licensed under GNU General Public License General Public License, see [LICENSE.md](LICENSE.md) for details.

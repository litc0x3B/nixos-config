# Repository Guidelines for AI Agents

NixOS flake configuration with Home Manager for multiple hosts (`litc-nixos-vm`, `litc-nixos-laptop`).

## Project Structure

- `flake.nix` — Flake entrypoint (inputs, outputs, `mkHost` helper, and home-manager integration).
- `configuration.nix` — Base system-level NixOS configuration shared across hosts.
- `programs.nix` — System-level `programs.*` configuration imported by `configuration.nix`.
- `non-nix-fixes.nix` — FHS compatibility mounts for fonts, themes, and icons (bindfs).
- `fhs-compat.nix` — FHS compatibility (nix-ld, appimage-run with DwarFS support and shared libraries).
- `v2rayn.nix` — Patched `v2rayn` package and `sing-box-tun` capability wrapper for passwordless TUN mode.
- `disko-config.nix` — Declarative disk partitioning configuration (Disko).
- `mac-style-plymouth/` — Custom Plymouth boot theme package (nixos-mac-style).
- `hosts/` — Host-specific configurations:
  - `hosts/litc-nixos-vm/` — VM host.
  - `hosts/litc-nixos-laptop/` — Laptop host.
  - `hosts/litc-nixos-desktop/` — Desktop host (NVIDIA GTX 1060).
- `home/` — Modular Home Manager configuration for user `litc`:
  - `home/default.nix` — Main entrypoint importing submodules.
  - `home/packages.nix` — User packages and utilities.
  - `home/symlinks.nix` — Symlinks configuration for user dotfiles (`~/.config/*`).
  - `home/zsh.nix` — Zsh shell and plugin configuration.
  - `home/env.nix` — Session environment variables
  - `home/misc.nix` — Miscellaneous settings (GTK, cursor, services, desktop entries, etc.).
  - `home/programs.nix` — User-level `programs.*` configuration (git, firefox, obsidian, btop, etc.).
  - `home/noctalia.nix` — Sets wallpaper image and dynamic host status for noctalia.
  - `home/wallpaper.png` — Wallpaper image used by noctalia module.
  - `home/kcolorscheme.colors` — KDE color scheme template for Noctalia & qtengine.
  - `home/umbriel-theme.toml` — Custom Umbriel theme template for Noctalia (with panel & title bar alpha).
  - `home/yazi.nix` — Yazi file manager configuration.
  - `home/zed.nix` — Zed editor configuration via Home Manager.
  - `home/rclone-sync.nix` — Background cloud sync service via rclone.
  - `home/chezmoi.nix` — Chezmoi configuration for mutable/stateful dotfiles.
  - `home/chezmoi-source/` — Source tree for state/configs managed by chezmoi.
  - `home/agy-patched.nix` — Custom package derivation for Antigravity CLI.
  - `home/recomplauncher-patched.nix` — Custom package derivation for RecompLauncher (bypasses NTFS/drive check).
  - `home/flatpak.nix` — Declarative Flatpak configuration via nix-flatpak.
  - `home/distrobox.nix` — Distrobox configuration and declarative container management.
  - `home/umbriel-helpers.nix` — Packaged `umbriel-layout-menu` and `umbriel-window-toggle` helper scripts for Umbriel.
  - `home/appimages.nix` — Declarative AppImage packages via `mkAppImage` (`appimageTools.wrapType2`).
  - `home/appimage-desktop-extract.py` — Build-time Python helper extracting and patching `.desktop` entries and icons from AppImages.
  - `home/config/` — Dotfiles and application configurations (niri, noctalia, kitty, zed, micro, umbriel).
  - `home/noctalia-plugins/ruh-vpn` — Local version of Noctalia ruh-vpn plugin with custom fixes.


## System Stack

- **OS**: NixOS (branch `nixos-26.05`).
- **Compositor**: Niri (launched via `niri-session`).
- **Login Manager**: `greetd` + `noctalia-greeter` (default) / `tuigreet` (VM override).
- **Default Shell**: Zsh (`oh-my-zsh`).
- **Default Terminal**: Kitty.

## Workflow & Rules for Agents

- **Validation**: Always verify changes before recommending applying:
  ```bash
  nix build .#nixosConfigurations.litc-nixos-vm.config.system.build.toplevel --dry-run
  ```
- **Applying changes**: User applies system changes via `nh`:
  ```bash
  nh os switch
  ```
- **Git tracking**: Remember that Nix Flakes only see files tracked by Git. Stage newly created files (`git add <file>`) before evaluation.
- **No breaking changes**: Keep NixOS options idiomatic and preserve existing comments/rationale.
- **Always ask before changing config:** Explain in detail what changes you are going to make and why they are needed and wait for response. Never proceed editing without explicit consent.
- **Ask if you need to make permanent changes:** You can perform necessary commands outside of the scope of this project or create and edit temporary files or files inside your dedicated agent folder. However if you need to execute tool that could introduce permanent changes you have to ask user explicitly.
- **Keep this file up to date**: If project structure or system stack changes you need to update this file. Keep it concise though.

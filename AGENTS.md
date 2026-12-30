# Repository Guidelines for AI Agents

NixOS flake configuration with Home Manager for multiple hosts (`litc-nixos-vm`, `litc-nixos-laptop`).

## Project Structure

- `flake.nix` — Flake entrypoint (inputs, outputs, `mkHost` helper, and home-manager integration).
- `configuration.nix` — Base system-level NixOS entrypoint shared across hosts.
- `system/` — Modular system-level NixOS configuration, derivations, and assets:
  - `system/nix.nix` — Nix settings, overlays, unfree config, and documentation options.
  - `system/packages.nix` — System-wide `environment.systemPackages`.
  - `system/boot.nix` — Bootloader timeout, kernel params, Plymouth, swap, and zswap.
  - `system/desktop.nix` — Display manager (`greetd` + `noctalia-greeter`), PipeWire, portals, fonts, and GNOME services.
  - `system/virtualisation.nix` — Podman and container registry settings.
  - `system/programs.nix` — System-level `programs.*` configuration.
  - `system/ccache.nix` — CCache module, Nix sandbox path, and `ccacheWrapper` overlay.
  - `system/non-nix-fixes.nix` — FHS compatibility mounts for fonts, themes, and icons (bindfs).
  - `system/fhs-compat.nix` — FHS compatibility (nix-ld, appimage-run with DwarFS support and shared libraries).
  - `system/v2rayn.nix` — Patched `v2rayn` package and `sing-box-tun` capability wrapper for passwordless TUN mode.
  - `system/agy-patched.nix`, `system/agy-hub-patched.nix` — Custom package derivations for Antigravity CLI and Hub.
  - `system/disko-config.nix` — Declarative disk partitioning configuration (Disko).
  - `system/mac-style-plymouth/` — Custom Plymouth boot theme package (nixos-mac-style).
- `hosts/` — Host-specific configurations:
  - `hosts/litc-nixos-vm/` — VM host.
  - `hosts/litc-nixos-laptop/` — Laptop host.
  - `hosts/litc-nixos-desktop/` — Desktop host (NVIDIA GTX 1060, declarative Sunshine virtual-output streaming in `sunshine.nix`).
- `home/` — Modular Home Manager configuration for user `litc`:
  - `home/default.nix` — Main entrypoint, base user identity/stateVersion, and submodule imports.
  - `home/theme.nix` — GTK, cursor, icon/theme XDG data links, `kdeglobals`, and window decoration dconf settings.
  - `home/services.nix` — User services (`rc-sync`, `udiskie`).
  - `home/xdg.nix` — XDG user dirs, `handlr`, default terminal, and web-app desktop entries.
  - `home/packages.nix` — User packages and utilities.
  - `home/symlinks.nix` — Symlinks configuration for user dotfiles (`~/.config/*`).
  - `home/zsh.nix` — Zsh shell and plugin configuration.
  - `home/env.nix` — Session environment variables and `home.sessionPath`.
  - `home/programs.nix` — User-level `programs.*` configuration (git, firefox, obsidian, btop, etc.).
  - `home/noctalia.nix` — Noctalia config, `my.noctalia.umbrielTheme` attrset option, and dynamic host settings.
  - `home/wallpaper.png` — Wallpaper image used by noctalia module.
  - `home/kcolorscheme.colors` — KDE color scheme template for Noctalia & qtengine.
  - `home/yazi.nix` — Yazi file manager configuration.
  - `home/zed.nix` — Zed editor configuration via Home Manager.
  - `home/chezmoi.nix` — Chezmoi configuration for mutable/stateful dotfiles.
  - `home/chezmoi-source/` — Source tree for state/configs managed by chezmoi.
  - `home/recomplauncher-patched.nix` — Custom package derivation for RecompLauncher (bypasses NTFS/drive check).
  - `home/flatpak.nix` — Declarative Flatpak configuration via nix-flatpak.
  - `home/distrobox.nix` — Distrobox configuration and declarative container management.
  - `home/umbriel-helpers.nix` — Packaged `umbriel-layout-menu` and `umbriel-window-toggle` helper scripts for Umbriel.
  - `home/appimages.nix` — Declarative AppImage configuration via `programs.appinix`.
  - `home/appimages.json` — AppImage manifest managed by `appinix` CLI.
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

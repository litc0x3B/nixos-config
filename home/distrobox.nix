{ pkgs, lib, osConfig, config, ... }:
let
  initHooksDir = "distrobox/hooks";
  initHook = flag: "sh /run/host${config.xdg.configHome}/${initHooksDir}/init-${flag}.sh";

  initScripts = {
    share-systemd = ''
      ln -s /run/host/run/systemd/system /run/systemd
      mkdir -p /run/dbus
      ln -s /run/host/run/dbus/system_bus_socket /run/dbus  
    '';
    base-pre = ''
      # chaotic aur
      pacman-key --init
      pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
      pacman-key --lsign-key 3056513887B78AEB
      pacman -U 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' --noconfirm
      pacman -U 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst' --noconfirm
      cat << 'EOF' >> /etc/pacman.conf
      [chaotic-aur]
      Include = /etc/pacman.d/chaotic-mirrorlist
      EOF

      pacman -Syu --noconfirm
    '';

    base = ''
      reflector --country RU --protocol https --latest 10 --sort rate --save /etc/pacman.d/mirrorlist
      usermod -s /usr/bin/zsh ${config.home.username}
    '';
  };
in
{
  xdg.configFile = lib.mapAttrs' (
    flag: body:
    lib.nameValuePair "${initHooksDir}/init-${flag}.sh" {
      executable = true;
      text = ''
        set -e
        # exec only once
        [ -f "/var/lib/.distrobox_init_${flag}" ] && exit 0

        ${body}

        # success flag
        touch "/var/lib/.distrobox_init_${flag}"
      '';
    }
  ) initScripts;

  programs.distrobox = {
    enable = true;
    package = pkgs.distrobox;

    settings = {
      clean_path = 1;
    };

    containers = {
      fedora = 
        {
          image = "fedora";
          packages = builtins.concatStringsSep " " [
            "fzf"
            "zoxide"
            ""
          ];
        };
      arch-base =
        let
          packages = [
            "reflector"
            "base-devel"
            "git"
            "yay"
            "yazi"
            "neovim"
            "kitty"
            "zsh"
            "zoxide"
            "fzf" #fzf-tab zsh plugin
          ];
        in
        {
          image = "archlinux:latest";
          pre_init_hooks = [(initHook "base-pre") (initHook "share-systemd")];
          additional_packages = "${builtins.concatStringsSep " " packages}";
          init_hooks = initHook "base";
          nvidia = builtins.elem "nvidia" osConfig.services.xserver.videoDrivers;
          entry = true;
        };
      arch =
        let
          packages = [
            "dotnet-sdk"
            "dotnet-runtime"
            "aspnet-runtime"
            "aspnet-targeting-pack"
            "python"
            "visual-studio-code-bin"
          ];
        in
        {
          additional_packages = "${builtins.concatStringsSep " " packages}";
          include = "arch-base";
          entry = true;
          exported_apps="code";
        };
        # appimages =
        #   let
        #     packages = [
        #       "appmanager"
        #     ];
        #   in
        #   {
        #     additional_packages = "${builtins.concatStringsSep " " packages}";
        #     include = "arch-base";
        #     entry = true;
        #     exported_apps="AppManager";
        #     volume = [
        #       "appimages-appimages:${config.home.homeDirectory}/Applications"
        #       "appimages-desktops-entries:${config.home.homeDirectory}/.local/share/applications"
        #       "appimages-bin:${config.home.homeDirectory}/.local/bin"
        #       "appimages-appmanager-share:${config.home.homeDirectory}/.local/share/app-manager"
        #     ];
        #     pre_init_hooks = writeInitScript "appimages-pre" ''
        #                   chown -R ${config.home.username}: \
        #                       ${config.home.homeDirectory}/Applications \
        #                       ${config.home.homeDirectory}/.local/share/applications \
        #                       ${config.home.homeDirectory}/.local/bin \
        #                       ${config.home.homeDirectory}/.local/share/app-manager \
        #     '';
        #   };
    };
  };
}

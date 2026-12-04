{
  pkgs,
  config,
  lib,
  ...
}:
{
  home.username = "litc";
  home.homeDirectory = "/home/litc";

  # Версия состояния Home Manager
  home.stateVersion = "26.05";

  manual = {
    html.enable = false;
    manpages.enable = false;
    json.enable = false;
  };

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  xdg.configFile."xdg-terminals.list".text = ''
    kitty.desktop
  '';

  xdg.configFile."kdeglobals".text = ''
    [General]
    ColorScheme=noctalia

    [Icons]
    Theme=${config.gtk.iconTheme.name}
  '';

  xdg.dataFile."icons/${config.gtk.iconTheme.name}".source =
    "${config.gtk.iconTheme.package}/share/icons/${config.gtk.iconTheme.name}";

  xdg.dataFile."themes/${config.gtk.theme.name}".source =
    "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}";

    xdg.dataFile."icons/${config.home.pointerCursor.name}".source =
      "${config.home.pointerCursor.package}/share/icons/${config.home.pointerCursor.name}";

  gtk = {
    enable = true;

    theme = {
      name = "adw-gtk3"; # Точное имя темы
      package = pkgs.adw-gtk3; # Пакет с темой в nixpkgs
    };

    iconTheme = {
      package = pkgs.tela-icon-theme;
      name = "Tela-blue-light";
    };

    gtk3.extraConfig = {
      gtk-decoration-layout = ":minimize,maximize,close";
    };

    gtk4.extraConfig = {
      gtk-decoration-layout = ":minimize,maximize,close";
    };
  };

  dconf.settings."org/gnome/desktop/wm/preferences" = {
    button-layout = ":minimize,maximize,close";
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  xdg.configFile."handlr/handlr.toml".text = ''
    expand_wildcards = true
  '';

  # xdg.mimeApps = {
  #   enable = true;
  #   defaultApplications = {
  #     "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
  #     "text/plain" = [ "dev.zed.Zed.desktop" ];
  #     "text/markdown" = [ "dev.zed.Zed.desktop" ];
  #     "text/x-csrc" = [ "dev.zed.Zed.desktop" ];
  #   };
  # };

  # home.packages =
  #   let
  #     handlr = pkgs.handlr-regex;
  #   in
  #   [
  #     (pkgs.writeShellScriptBin "xdg-open" ''
  #       exec ${lib.getExe handlr} open "$@"
  #     '')
  #   ];

  home.file."${config.programs.obsidian.vaults.Vault.target}/.keep".text = "";

  services.rc-sync = {
    enable = true;
    settings = {
      global_flags = "--resilient --recover --max-lock %tm";
      sync_freq_minutes = 4;
      mappings = {
        sync = {
          path1 = "~/Sync";
          path2 = "gd-loli:save_files";
        };
        wallpaper = {
          path1 = "~/Pictures/Wallpapers";
          path2 = "gd-loli:linux-sync/wallpapers";
        };
      };
    };
  };

  # Автомонтирование внешних дисков для Wayland-окружения
  home.packages = [ pkgs.udiskie ];
  services.udiskie = {
    enable = true;
    notify = false;
    tray = "never";
  };

  xdg.desktopEntries.discord-web = {
    name = "Discord Web";
    exec = "${lib.getExe pkgs.chromium} --app=https://discord.com/app";
    icon = "discord";
    settings = {
      StartupWMClass = "chrome-discord.com__app-Default";
    };
  };

  xdg.desktopEntries.gemini-web = {
    name = "Gemini Web";
    exec = "${lib.getExe pkgs.chromium} --app=https://gemini.google.com/app";
    icon = ./gemini-icon.svg;
    settings = {
      StartupWMClass = "chrome-gemini.google.com__app-Default";
    };
  };

  home.sessionPath = [ "$HOME/.local/bin" ];

  # services.amberol.enable = true;
}

{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  obsidianVault = rec {
    name = "Vault";
    path = "Obsidian/${name}";
  };

  # Declarative native messaging host for Pywalfox Firefox extension provided by Noctalia
  noctalia-firefox-theme-host = pkgs.runCommand "noctalia-firefox-theme-host" { } ''
        wrapper=$out/bin/noctalia-firefox-host
        mkdir -p $out/bin $out/lib/mozilla/native-messaging-hosts
        cat > $wrapper << 'EOF'
        #!/usr/bin/env bash
        exec ${pkgs.noctalia}/bin/noctalia "$@"
        EOF
        chmod +x $wrapper

        cat > $out/lib/mozilla/native-messaging-hosts/pywalfox.json << EOF
    {
      "name": "pywalfox",
      "description": "Noctalia Firefox theme native messaging host",
      "path": "$wrapper",
      "type": "stdio",
      "allowed_extensions": [
        "pywalfox@frewacom.org"
      ]
    }
    EOF
  '';
in
{
  home.username = "litc";
  home.homeDirectory = "/home/litc";

  # Версия состояния Home Manager
  home.stateVersion = "26.05";

  # Программы и настройки пользователя
  programs.git = {
    enable = true;
    settings.user = {
      name = "litc0x3B";
      email = "ur.waifu.is.explosive.loli@gmail.com";
    };
  };

  manual = {
    html.enable = false;
    manpages.enable = false;
    json.enable = false;
  };

  programs.home-manager.enable = true;
  programs.nix-index.enable = true;

  programs.vscode = {
    enable = true;
    # package = pkgs.vscode-fhsWithPackages (ps: with ps; [ ]);
    #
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

  programs.firefox = {
    enable = true;

    policies.SearchEngines = {
      Default = "google-russia";
      Add = [
        {
          Name = "google-russia";
          URLTemplate = "https://www.google.com/search?q={searchTerms}&gl=ru";
          SuggestURLTemplate = "https://www.google.com/complete/search?client=firefox&q={searchTerms}&gl=ru";
          Method = "GET";
          IconURL = "https://www.google.com/favicon.ico";
          Alias = "@gr";
        }
      ];
    };

    nativeMessagingHosts = [
      noctalia-firefox-theme-host
    ];

    profiles = {
      "default" = {
        id = 0;
        path = "g2pc3f7n.default";
        settings = {
          # "browser.startup.homepage" = "https://nixos.org";
          # "browser.search.region" = "GB";
          # "browser.search.isUS" = false;
          # "distribution.searchplugins.defaultLocale" = "en-GB";
          # "general.useragent.locale" = "en-GB";
          # "browser.bookmarks.showMobileBookmarks" = true;
          # "browser.newtabpage.pinned" = [{
          #   title = "Gemini";
          #   url = "https://gemini.google.com";
          # }];
          "browser.sessionstore.max_resumed_crashes" = 0;
          "browser.newtabpage.activity-stream.showSearch" = false;
          "browser.newtabpage.activity-stream.feeds.topsites" = false;
          "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
          "browser.ctrlTab.sortByRecentlyUsed" = true;
        };
        extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
          ublock-origin
          pywalfox
          raindropio
          unofficial-saladict-popup-dictionary
        ];
      };
    };
  };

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
  };

  programs.btop = {
    enable = true;
    settings = {
      color_theme = "noctalia";
      vim_keys = true;
    };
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

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = false;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      common = {
        default = [
          "gnome"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gnome" ];
        "org.freedesktop.impl.portal.AppChooser" = [ "gtk" ];
      };
    };
  };

  programs.obsidian = {
    enable = true;
    vaults."${obsidianVault.name}" = {
      enable = true;
      target = obsidianVault.path;
    };
  };

  home.file."${obsidianVault.path}/.keep".text = "";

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

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.mpv = {
    enable = true;
    scripts = [ pkgs.mpvScripts.uosc ];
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

  imports = [ inputs.sda-qt6.homeManagerModules.default ];
  programs.sda-qt6.enable = true;
  home.sessionPath = [ "$HOME/.local/bin" ];


  # services.amberol.enable = true;
}

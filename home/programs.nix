{
  config,
  pkgs,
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
  imports = [ inputs.sda-qt6.homeManagerModules.default ];

  # Программы и настройки пользователя
  programs.git = {
    enable = true;
    settings.user = {
      name = "litc0x3B";
      email = "ur.waifu.is.explosive.loli@gmail.com";
    };
  };

  programs.home-manager.enable = true;
  programs.nix-index.enable = true;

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

  programs.btop = {
    enable = true;
    settings = {
      color_theme = "noctalia";
      vim_keys = true;
    };
  };

  programs.obsidian = {
    enable = true;
    package = pkgs.unstable.obsidian;
    vaults."${obsidianVault.name}" = {
      enable = true;
      target = obsidianVault.path;
    };
  };
  home.file."${config.programs.obsidian.vaults.Vault.target}/.keep".text = "";

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.mpv = {
    enable = true;
    scripts = [ pkgs.mpvScripts.uosc ];
    config = {
      screenshot-directory = "~/Pictures/mpv";
    };
  };

  programs.sda-qt6.enable = true;

  programs.vesktop = {
    enable = true;
    mutableSettings = true;
    settings = {
      hardwareAcceleration = true;
      hardwareVideoAcceleration = true;
      hardwareVideoEncoding = true;
      clickTrayToShowHide = true;
      nativeTitleBar = true;
    };
  };
}

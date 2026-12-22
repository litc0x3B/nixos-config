{
  lib,
  pkgs,
  ...
}:

{
  # Audio (PipeWire)
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;

    # # Запрещаем Chromium/Electron/WebRTC-клиентам менять громкость источников захвата
    # # (микрофона и виртуального источника vencord-screen-share при демонстрации экрана в Vesktop)
    # extraConfig.pipewire-pulse."99-block-webrtc-source-volume" = {
    #   "pulse.rules" = [
    #     {
    #       matches = [
    #         { "application.name" = "vesktop"; }
    #         { "application.name" = "WEBRTC VoiceEngine"; }
    #         { "application.name" = "Chromium"; }
    #         { "application.name" = "Chromium input"; }
    #         { "application.process.binary" = "Discord"; }
    #         { "application.process.binary" = "vesktop"; }
    #         { "application.process.binary" = "electron"; }
    #       ];
    #       actions = {
    #         quirks = [ "block-source-volume" ];
    #       };
    #     }
    #   ];
    # };
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };

  environment.pathsToLink = [ "/share/icons" ];

  fonts.packages = [ pkgs.nerd-fonts.fira-code ];

  # Display Manager / Greeter (по умолчанию Noctalia Greeter)
  services.displayManager.noctalia-greeter = {
    enable = lib.mkDefault true;
    passwordlessSyncUsers = [ "litc" ];
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
    };
    settings = {
      #TODO: sync with home manager config values
      cursor = {
        size = 24;
      };
      appearance.hide_logo = true;
    };
  };

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        user = "greeter";
      };
    };
  };

  # GNOME Keyring & unlock via greetd PAM
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  # GNOME Services & Nautilus integration
  services.gvfs.enable = true; # Virtual filesystem (trash, smb, sftp, mtp)
  services.udisks2.enable = true; # Storage devices & external drive mounting
  services.gnome.sushi.enable = true; # File preview on Spacebar
  services.gnome.tinysparql.enable = true; # File indexer & search database (Tracker)

  xdg.portal = {
    xdgOpenUsePortal = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
    ];
    config = {
      umbriel = {
        default = [
          "umbriel"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gnome" ];
        "org.freedesktop.impl.portal.AppChooser" = [ "gtk" ];
      };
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
}

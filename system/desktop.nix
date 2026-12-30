{
  lib,
  pkgs,
  config,
  inputs,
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
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };

  environment.pathsToLink = [ "/share/icons" ];

  fonts.packages = with pkgs; [ nerd-fonts.fira-code inter];

    programs.qtengine = {
    enable = true;
    config = {
      theme = {
        colorScheme = "/home/litc/.local/share/color-schemes/noctalia.colors";
        iconTheme = config.home-manager.users.litc.gtk.iconTheme.name;
        style = "breeze";
      };
      misc = {
        singleClickActivate = false;
        menusHaveIcons = true;
        shortcutsForContextMenus = true;
      };

      font = {
        family = "Inter";
        size = 10;
        weight = -1;
      };

      fontFixed = {
        family = "FiraCode Nerd Font";
        size = 10;
        weight = -1;
      };
    };
  };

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

  programs.umbriel =
    let
      ccacheArgs = lib.optionalAttrs config.programs.ccache.enable {
        stdenv = pkgs.ccacheStdenv;
      };
    in
    {
      enable = true;
      package =
        (pkgs.callPackage "${inputs.nixpkgs-unstable}/pkgs/by-name/um/umbriel/package.nix" ccacheArgs)
        .overrideAttrs
          (old: {
            doCheck = false;
            mesonFlags = (old.mesonFlags or [ ]) ++ [ (lib.mesonEnable "tests" false) ];
          });
      portalPackage =
        (pkgs.callPackage
          "${inputs.nixpkgs-unstable}/pkgs/by-name/xd/xdg-desktop-portal-umbriel/package.nix"
          ccacheArgs
        )
        .overrideAttrs
          (old: {
            doCheck = false;
            mesonFlags = (old.mesonFlags or [ ]) ++ [ (lib.mesonBool "tests" false) ];
          });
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

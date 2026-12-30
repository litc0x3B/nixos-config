{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  programs.zsh.enable = true;

  programs.cdemu = {
    # disabled because it relies on additional kernel module
    enable = false;
    gui = false;
  };

  programs.fuse.enable = true;

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep-since 4d --keep 3 --optimise";
    };
    flake = "/home/litc/Nixos";
  };

  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "kitty";
  };

  programs.steam = {
    enable = true;
    package = pkgs.steam;
    extraCompatPackages = with pkgs; [
      unstable.proton-ge-bin
      steamtinkerlaunch
    ];
  };

  programs.localsend.enable = true;

  programs.noctalia = {
    enable = true;

    # Enables NetworkManager, Bluetooth, UPower, and a power profile service.
    recommendedServices.enable = true;
    package =
      (pkgs.callPackage "${inputs.nixpkgs-unstable}/pkgs/by-name/no/noctalia/package.nix" (
        lib.optionalAttrs config.programs.ccache.enable {
          stdenv = pkgs.ccacheStdenv;
        }
      ))
      .overrideAttrs
        (old: {
          doCheck = false;
          mesonFlags =
            map (f: if lib.hasPrefix "-Dtests=" f then lib.mesonEnable "tests" false else f)
              (old.mesonFlags or [ ]);
        });
  };

  programs.gnome-disks.enable = true;

  programs.dconf.enable = true;
}

{
  config,
  pkgs,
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
    };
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
  };

  programs.dconf.enable = true;

  programs.umbriel.enable = true;
}

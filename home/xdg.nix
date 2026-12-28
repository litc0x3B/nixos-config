{
  pkgs,
  lib,
  ...
}:
{
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  xdg.configFile."xdg-terminals.list".text = ''
    kitty.desktop
  '';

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

  xdg.desktopEntries.nixsearch = {
    name = "NixOS Search";
    exec = "${lib.getExe pkgs.chromium} --app=https://search.nixos.org/";
    icon = ./nix-icon.svg;
    settings = {
      StartupWMClass = "chrome-search.nixos.org-Default";
    };
  };
}

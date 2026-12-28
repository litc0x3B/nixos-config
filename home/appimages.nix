{ myConfig, pkgs, ... }:
{
  programs.appinix = {
    enable = true;
    manifestFile = ./appimages.json;
    manifestWritePath = "${myConfig.fullHomePath}/appimages.json";
    defaultExtraPkgs = myConfig.commonLibs pkgs;
    defaultMode = "wrapper";

    knownTags = [
      "common"
      "desktop"
      "laptop"
      "vm"
    ];
    tags = [ "common" ];
    overrides = {
      definer = {
        mode = "wrapper";
      };
      umbriel-settings = {
        # extraPkgs = [
        #   (pkgs.python3.withPackages (
        #     pkgs: with pkgs; [
        #       pyside6
        #       tomlkit
        #       lupa
        #     ]
        #   ))
        #   pkgs.qt6.qtwebengine
        # ];
      };
    };
  };
}

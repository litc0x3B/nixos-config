{ myConfig, pkgs, ... }:
{
  programs.appinix = {
    enable = true;
    manifestFile = ./appimages.json;
    manifestWritePath = "${myConfig.fullHomePath}/appimages.json";
    defaultExtraPkgs = [pkgs.icu];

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
      osu = {
        # extraPkgs = [pkgs.icu];
      };
    };
  };
}

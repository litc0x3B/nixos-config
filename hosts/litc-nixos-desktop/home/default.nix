{
  lib,
  config,
  myConfig,
  self,
  pkgs,
  inputs,
  ...
}:
let
  mkLinks = import ../../../home/mk-links.nix {
    inherit
      lib
      config
      myConfig
      self
      ;
    homePath = myConfig.hostHomePath;
    basePath = myConfig.basePath;
  };
in
{

  imports = [./autostart-fixes.nix];
  xdg.configFile =
    mkLinks "" [
      { "umbriel/host-overrides.toml" = "umbriel.toml"; }
      { "noctalia/host-overrides.toml" = "noctalia.toml"; }
    ];

  services.rc-sync.settings.mappings = {
    gd-loli-full = {
      path1 = "/mnt/storage/GoogleDriveLoli";
      path2 = "gd-loli:/";
      allow_init_non_empty = false;
      extra_flags_init = "--resync-mode path2";
    };
    sync.enabled = false;
    wallpaper.enabled = false;
  };

  home.file."Pictures/Drive Pictures".source =
    config.lib.file.mkOutOfStoreSymlink "/mnt/storage/GoogleDriveLoli/pictures";
  home.file."Pictures/Wallpapers".source =
    config.lib.file.mkOutOfStoreSymlink "/mnt/storage/GoogleDriveLoli/linux-sync/wallpapers";
  home.file."Sync".source =
    config.lib.file.mkOutOfStoreSymlink "/mnt/storage/GoogleDriveLoli/save_files";
  home.file."Downloads".source = config.lib.file.mkOutOfStoreSymlink "/mnt/storage/Downloads";
  home.file."Music".source = config.lib.file.mkOutOfStoreSymlink "/mnt/storage/Music";
  home.file."Videos".source = config.lib.file.mkOutOfStoreSymlink "/mnt/storage/Videos";

  home.activation = {
    myActivationAction = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      # Не роняем активацию Home Manager, если ntfs3 не смог смонтировать /mnt/storage (например, из-за dirty-флага)
      mkdir -p /mnt/storage/Downloads /mnt/storage/Music /mnt/storage/Videos 2>/dev/null || true
    '';

    linkSteamCompatdata = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      target="${config.home.homeDirectory}/Prefixes/steam"
      link="/mnt/storage/SteamLibrary/steamapps/compatdata"

      # Не роняем активацию, если /mnt/storage не смонтирован
      if [ -d "/mnt/storage/SteamLibrary/steamapps" ]; then
        mkdir -p "$target"
        if [ -L "$link" ]; then
          if [ "$(readlink "$link")" != "$target" ]; then
            ln -sfn "$target" "$link"
          fi
        elif [ -d "$link" ]; then
          echo "warning: $link is a real directory; move its contents to $target and remove it so it can be symlinked" >&2
        else
          ln -s "$target" "$link"
        fi
      fi
    '';
  };

  home.packages = with pkgs; [
    # w engine
    linux-wallpaperengine
    ffmpeg

    gale
    # (callPackage ../../../home/recomplauncher-patched.nix {
    #   recomplauncherFlake = inputs.recomplauncher;
    # })

    # osu-lazer-bin
    # deadlock-mod-manager
  ];

  programs.appinix = {
    tags = ["desktop"];
  };
}

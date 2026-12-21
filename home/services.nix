{
  pkgs,
  ...
}:
{
  services.rc-sync = {
    enable = true;
    settings = {
      global_flags = "--resilient --recover --max-lock %tm";
      sync_freq_minutes = 15;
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

    services.mpd.enable = true;

  # services.amberol.enable = true;
}

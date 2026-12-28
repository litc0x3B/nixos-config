{
  pkgs,
  config,
  lib,
  ...
}:
{
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  xdg.configFile."kdeglobals".text = ''
    [General]
    ColorScheme=noctalia

    [Icons]
    Theme=${config.gtk.iconTheme.name}
  '';

  xdg.dataFile."icons/${config.gtk.iconTheme.name}".source =
    "${config.gtk.iconTheme.package}/share/icons/${config.gtk.iconTheme.name}";

  xdg.dataFile."themes/${config.gtk.theme.name}".source =
    "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}";

  xdg.dataFile."icons/${config.home.pointerCursor.name}".source =
    "${config.home.pointerCursor.package}/share/icons/${config.home.pointerCursor.name}";

  gtk = {
    enable = true;

    theme = {
      name = "adw-gtk3"; # Точное имя темы
      package = pkgs.adw-gtk3; # Пакет с темой в nixpkgs
    };

    iconTheme = {
      package = pkgs.tela-icon-theme;
      name = "Tela-blue-dark";
    };

    gtk3.extraConfig = {
      gtk-decoration-layout = ":minimize,close";
    };

    gtk4.extraConfig = {
      gtk-decoration-layout = ":minimize,close";
    };

    font.size = 10;
    font.name = "Inter";
  };

  dconf.settings."org/gnome/desktop/wm/preferences" = {
    button-layout = ":minimize,close";
  };

   dconf.settings = {
    "org/gnome/desktop/interface" = {
      text-scaling-factor = lib.mkDefault 1;
    };
  };

}

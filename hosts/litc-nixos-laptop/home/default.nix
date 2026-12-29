{
  pkgs,
  lib,
  myConfig,
  config,
  self,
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
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      text-scaling-factor = 0.85;
    };
  };

  gtk = {
    iconTheme = {
      package = lib.mkForce (pkgs.tela-icon-theme);
      name = lib.mkForce "Tela-purple-light";
    };
    font.size = lib.mkForce 11;
  };

  home.pointerCursor.name = lib.mkForce "Bibata-Modern-Ice";

  xdg.configFile = mkLinks "" [
    { "kitty/host-overrides.conf" = "kitty.conf"; }
    { "umbriel/host-overrides.toml" = "umbriel.toml"; }
  ];

  xdg.stateFile = mkLinks "" [
    { "noctalia/settings.toml" = "noctalia.toml"; }
  ];

  programs.zed-editor.userSettings = {
    ui_font_size = 14;
    buffer_font_size = 13;
    project_panel.indent_size = 12;
    project_panel.default_width = 120;
  };

  my.noctalia.umbrielTheme.colors = {
    background = "#{{colors.surface_container.default.hex_stripped}}F2";
    insert_hint = "#{{colors.tertiary.default.hex_stripped}}F2";
    overview.background_tint = "#{{colors.surface.default.hex_stripped}}F2";
    title_bar = {
      background = "#{{colors.surface_container.default.hex_stripped}}F2";
      background_unfocused = "#{{colors.surface.default.hex_stripped}}F2";
    };
  };
}

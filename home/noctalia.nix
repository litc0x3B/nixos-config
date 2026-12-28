{
  osConfig,
  myConfig,
  config,
  pkgs,
  lib,
  ...
}:
let
  tomlFormat = pkgs.formats.toml { };
  umbrielThemeFile = tomlFormat.generate "umbriel-theme.toml" config.my.noctalia.umbrielTheme;
  umbrielSettingsPaletteFile = pkgs.writeText "umbriel-settings-palette.conf" ''
    # Written by Noctalia for Umbriel Settings; regenerated on every theme change.
    <* for name, value in colors *>
    {{ name }}={{ value.default.hex }}
    <* endfor *>
  '';
in
{
  options.my.noctalia.umbrielTheme = lib.mkOption {
    type = tomlFormat.type;
    default = { };
    description = "Noctalia template attrset for Umbriel theme generation.";
  };

  config = {
    my.noctalia.umbrielTheme = lib.mapAttrsRecursive (_: lib.mkDefault) {
      colors = {
        background = "#{{colors.surface_container.default.hex_stripped}}CC";
        text_primary = "#{{colors.on_surface.default.hex_stripped}}FF";
        text_muted = "#{{colors.on_surface_variant.default.hex_stripped}}FF";
        accent_primary = "#{{colors.primary.default.hex_stripped}}FF";
        accent_secondary = "#{{colors.secondary.default.hex_stripped}}FF";
        warning = "#{{colors.tertiary.default.hex_stripped}}FF";
        error = "#{{colors.error.default.hex_stripped}}FF";
        insert_hint = "#{{colors.tertiary.default.hex_stripped}}80";
        backdrop = "#{{colors.surface_variant.default.hex_stripped}}FF";

        border = {
          focused = "#{{colors.primary.default.hex_stripped}}FF";
          unfocused = "#{{colors.surface_variant.default.hex_stripped}}FF";
          outer = "#{{colors.terminal_background.default.hex_stripped}}FF";
        };

        overview = {
          background_tint = "#{{colors.surface.default.hex_stripped}}88";
          badge = "#{{colors.primary.default.hex_stripped}}FF";
          workspace_background = "#{{colors.surface.default.hex_stripped}}FF";
        };

        tab_bar = {
          background = "#{{colors.surface_container.default.hex_stripped}}FF";
          text = "#{{colors.on_surface_variant.default.hex_stripped}}FF";
          active = "#{{colors.primary.default.hex_stripped}}FF";
          active_text = "#{{colors.on_primary.default.hex_stripped}}FF";
          active_unfocused = "#{{colors.surface_variant.default.hex_stripped}}FF";
          active_unfocused_text = "#{{colors.on_surface.default.hex_stripped}}FF";
          urgent = "#{{colors.error.default.hex_stripped}}FF";
          urgent_text = "#{{colors.on_error.default.hex_stripped}}FF";
        };

        title_bar = rec {
          background = "#{{colors.background.default.hex_stripped}}CC";
          background_unfocused = background;
          text = "#{{colors.on_background.default.hex_stripped}}FF";
          text_unfocused = text;
          close = "#{{colors.error.default.hex_stripped}}FF";
          close_glyph = "#{{colors.on_error.default.hex_stripped}}FF";
          close_glyph_hover = "#{{colors.on_error.default.hex_stripped}}FF";
          maximize = "#{{colors.primary.default.hex_stripped}}FF";
          maximize_glyph = "#{{colors.on_primary.default.hex_stripped}}FF";
          maximize_glyph_hover = "#{{colors.on_primary.default.hex_stripped}}FF";
          minimize = "#{{colors.secondary.default.hex_stripped}}FF";
          minimize_glyph = "#{{colors.on_secondary.default.hex_stripped}}FF";
          minimize_glyph_hover = "#{{colors.on_secondary.default.hex_stripped}}FF";
        };
      };

      window_rule = [
        {
          match.is_scratchpad = true;
          border_color_focused = "#{{colors.tertiary.default.hex_stripped}}FF";
          border_color_unfocused = "#{{colors.tertiary_container.default.hex_stripped}}FF";
        }
      ];
    };

    xdg.configFile."noctalia/config.toml".text =
      let
        includeFiles = [
          "${myConfig.fullHomePath}/config/noctalia/miku-dayo.toml"
        ]
        ++ lib.optional (
          config.xdg.configFile ? "noctalia/host-overrides.toml"
        ) "${config.home.homeDirectory}/.config/noctalia/host-overrides.toml";
      in
      ''
      [include]
      autoload = false
      files = [${lib.concatMapStringsSep ", " (p: ''"${p}"'') includeFiles}]

      # [wallpaper.default]
      # path = "${./wallpaper.png}"

      [plugin_settings."mindnbytes/nix-status"]
      flake_dir = "${myConfig.basePath}"
      nixos_configuration = "${osConfig.networking.hostName}"

      [theme.templates.user.kcolorscheme]
      input_path = "${myConfig.fullHomePath}/kcolorscheme.colors"
      output_path = "${config.home.homeDirectory}/.local/share/color-schemes/noctalia.colors"

      [theme.templates.user.umbriel]
      input_path = "${umbrielThemeFile}"
      output_path = "${config.home.homeDirectory}/.config/umbriel/noctalia-theme.toml"

      [theme.templates.user.umbriel_settings]
      input_path = "${umbrielSettingsPaletteFile}"
      output_path = "${config.home.homeDirectory}/.config/umbriel-settings/noctalia-palette.conf"

      [theme.templates.user.obsidian_extra]
      input_path = "/home/litc/.local/state/noctalia/community-templates/obsidian/obsidian.css"
      output_path = "/home/litc/Obsidian/Vault/.obsidian/snippets/noctalia.css"

      [shell]
      avatar_path = "${./lavenza-breakfast.jpg}"
    '';
  };
}

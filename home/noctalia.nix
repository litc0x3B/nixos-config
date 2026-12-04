{
  osConfig,
  myConfig,
  config,
  pkgs,
  ...
}:
{
  xdg.configFile."noctalia/config.toml".text = ''
    [include]
    autoload = false
    files = ["${myConfig.fullHomePath}/config/noctalia/miku-dayo.toml"]

    # [wallpaper.default]
    # path = "${./wallpaper.png}"

    [plugin_settings."mindnbytes/nix-status"]
    flake_dir = "${myConfig.basePath}"
    nixos_configuration = "${osConfig.networking.hostName}"

    [theme.templates.user.kcolorscheme]
    input_path = "${myConfig.fullHomePath}/kcolorscheme.colors"
    output_path = "${config.home.homeDirectory}/.local/share/color-schemes/noctalia.colors"

    [theme.templates.user.umbriel]
    input_path = "${myConfig.fullHomePath}/umbriel-theme.toml"
    output_path = "${config.home.homeDirectory}/.config/umbriel/noctalia-theme.toml"

    [theme.templates.user.obsidian_extra]
    input_path = "/home/litc/.local/state/noctalia/community-templates/obsidian/obsidian.css"
    output_path = "/home/litc/Obsidian/Vault/.obsidian/snippets/noctalia.css"

    [shell]
    avatar_path = "${./lavenza-breakfast.jpg}"
  '';
}

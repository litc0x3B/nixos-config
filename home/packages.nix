{ pkgs, inputs, ... }:
{
  home.packages = with pkgs; [
    xdg-terminal-exec # what is that?
    unstable.heroic
    # installed globally
    # noctalia

    # dorion  #discord client
    (unstable.lutris.override {
      lutris-unwrapped = unstable.lutris-unwrapped.overridePythonAttrs (old: {
        dependencies = (old.dependencies or [ ]) ++ [ unstable.python3Packages.pefile ];
      });
    })
    # cine # mpv based video player
    telegram-desktop
    file-roller
    rclone
    obsidian

    #dependencies for youtube music noctalia plugin
    yt-dlp
    # mpv #installed with hm
    jq
    curl
    netcat-openbsd

    # search noctalia plugin
    xdg-utils

    #dependencies for ruh vpn noctalia plugin
    # sing-box
    procps
    (python3.withPackages (
      ps: with ps; [
        pydantic
        aiofiles
        aiohttp
        aiohttp-socks


        # wallpaper depth deps
        numpy
        onnxruntime
        pillow
      ]
    ))

    #nix search plugin
    nix-search-tv
    fzf # also needed for zoxide and yazi (yazi probably has it as dependency?)

    # development and shit
    nodejs

    zoxide # smart cd, supports yazi integration

    lazygit
    kitty
    # micro
    chezmoi

    # rclone-ui
    ncdu
    miktex

    antigravity-cli
    antigravity-hub

    # pkgs.agy.antigravity-hub
    # niri-window-pin
    rc-sync
    pkgs.unfree.ouch-rar

    #nvim kickstart
    neovim
    git
    gcc
    unzip
    gnumake
    ripgrep
    fd
    tree-sitter

    nixos-anywhere
    seahorse

    hyprpicker
    onlyoffice-desktopeditors
    # pixelorama
    pkgs.unfree.aseprite

    pavucontrol
    tailspin
    nix-alien

    godotPackages_4_7.godot-mono
    gamescope
    mission-center
    qbittorrent
    super-productivity
    cowsay

    file
    handlr-regex
    inputs.app-manager.packages.${pkgs.stdenv.hostPlatform.system}.default
    junction
    v2rayn
    # gui-for-singbox
    baobab
    # quiver-launcher
    # inputs.sda-qt6.packages.${system}.default
    # ristretto
    # gapless
    # amberol
    # semito
  ];
}

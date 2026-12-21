{ pkgs, inputs, ... }:
{
  home.packages = with pkgs; [
    # inputs.nix-software-center.packages.${stdenv.hostPlatform.system}.nix-software-center
    unstable.boilr
    sgdboop
    unstable.steam-art-manager
    euphonica
    protonplus
    ignition

    #############################
    # here i started adding packages to the top of the list cuz i'm lazy bitch and don't want to scroll
    xdg-terminal-exec # what is that?
    heroic

    # dorion  #discord client
    (lutris.override {
      lutris-unwrapped = lutris-unwrapped.overridePythonAttrs (old: {
        dependencies = (old.dependencies or [ ]) ++ [ python3Packages.pefile ];
      });
      # extraLibraries = pkgs: [
      #       libGL
      #       libglvnd
      #     ];
    })
    # cine # mpv based video player
    telegram-desktop
    file-roller
    rclone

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
    # handlr-regex
    # inputs.app-manager.packages.${pkgs.stdenv.hostPlatform.system}.default
    # junction
    v2rayn
    baobab
    gthumb
  ];
}

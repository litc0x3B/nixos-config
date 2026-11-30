{ pkgs, inputs, ... }:
let
  pkgs-agy = import inputs.nixpkgs-agy {
    config = { inherit (pkgs.config) allowUnfree; };
    system = pkgs.stdenv.hostPlatform.system;
  };
  pkgs-unfree = import inputs.nixpkgs-unfree {
    config = { inherit (pkgs.config) allowUnfree; };
    system = pkgs.stdenv.hostPlatform.system;
  };

  rawAppManager = inputs.app-manager.packages.${pkgs.stdenv.hostPlatform.system}.default;
  fhsArgs = pkgs.appimageTools.defaultFhsEnvArgs;
  appManagerFhs = pkgs.buildFHSEnv (
    pkgs.lib.recursiveUpdate fhsArgs {
      name = "app-manager";
      targetPkgs = pkgs: [
        rawAppManager
        pkgs.appimageTools.appimage-exec
      ] ++ fhsArgs.targetPkgs pkgs;
      runScript = "${rawAppManager}/bin/app-manager";
      extraInstallCommands = ''
        mkdir -p $out/share
        cp -r ${rawAppManager}/share/* $out/share/ 2>/dev/null || true
        if [ -d $out/share/applications ]; then
          substituteInPlace $out/share/applications/*.desktop \
            --replace-warn "${rawAppManager}/bin/app-manager" "$out/bin/app-manager" || true
        fi
      '';
    }
  );
in
{
  home.packages = with pkgs; [
    xdg-terminal-exec # what is that?
    heroic
    # installed globally
    # noctalia

    # dorion  #discord client
    vesktop
    (lutris.override {
      lutris-unwrapped = lutris-unwrapped.overridePythonAttrs (old: {
        dependencies = (old.dependencies or [ ]) ++ [ python3Packages.pefile ];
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
    sing-box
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

    (callPackage ./agy-patched.nix {
      pkgs = pkgs-agy;
      agypatch = inputs.agypatch;
    })

    (callPackage ./agy-hub-patched.nix {
      pkgs = pkgs-agy;
      agypatch = inputs.agypatch;
    })
    # pkgs-agy.antigravity-hub
    # niri-window-pin
    rc-sync
    pkgs-unfree.ouch-rar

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
    pkgs-unfree.aseprite
    dotnet-sdk_10
    # roslyn
    devenv
    uv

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
    rawAppManager
    pkgs.junction
    # gui-for-singbox
    v2rayn
    baobab
    # quiver-launcher
    # inputs.sda-qt6.packages.${system}.default
    # ristretto
    # gapless
    # amberol
    # semito
  ];
}

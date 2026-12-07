{
  pkgs,
  ...
}:

{
  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    wget
    # foot
    nautilus-python # probably needed for open-any-terminal
    nautilus
    loupe
    unstable.gnome-secrets
    ffmpegthumbnailer
    libheif

    git
    xeyes # xserver test utility
    # xwayland-satellite
    nixd # nix lsp
    nixfmt # nix code formatter
    btop
    # antigravity-cli
    nodejs
    distrobox
    fastfetch
    yazi

    #secrets and shit
    sops
    age

    # kdePackages.kate
    kdePackages.breeze
  ];
}

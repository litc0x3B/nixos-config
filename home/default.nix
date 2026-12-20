{
  ...
}:
{
  imports = [
    ./theme.nix
    ./services.nix
    ./xdg.nix
    ./programs.nix
    ./symlinks.nix
    ./packages.nix
    ./yazi.nix
    ./zsh.nix
    ./env.nix
    ./noctalia.nix
    ./chezmoi.nix
    ./zed.nix
    ./flatpak.nix
    ./distrobox.nix
    ./umbriel-helpers.nix
    ./dev-packages.nix
    ./appimages.nix
    ./app-manager.nix
  ];

  home.username = "litc";
  home.homeDirectory = "/home/litc";

  # Версия состояния Home Manager
  home.stateVersion = "26.05";

  manual = {
    html.enable = false;
    manpages.enable = false;
    json.enable = false;
  };
}

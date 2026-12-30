# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  pkgs,
  ...
}:

{
  imports = [
    ./system/fhs-compat.nix
    ./system/programs.nix
    ./system/ccache.nix
    # ./system/v2rayn.nix
    ./system/nix.nix
    ./system/packages.nix
    ./system/boot.nix
    ./system/desktop.nix
    ./system/virtualisation.nix
    ./system/fhs-compat-share.nix
    ./system/software-center-pkgs.nix
  ];

  # Настройки загрузчика (bootloader) перенесены в hosts/<hostName>/default.nix
  # Hostname задается в flake.nix / hosts/<hostName>

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;
  networking.firewall.enable = false;

  # Set your time zone.
  time.timeZone = "Europe/Moscow";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocales = [
      "ru_RU.UTF-8/UTF-8"
    ];


  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.litc = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "cdrom"
    ];
    shell = pkgs.zsh;
    initialPassword = "1234";
    packages = with pkgs; [
      tree
    ];
  };

  security.polkit.enable = true;
  # Нужно в unstable
  security.polkit.enablePkexecWrapper = true;
  security.sudo.extraConfig = ''
    # Символ \u0007 (BEL) заставит терминал среагировать при появлении промпта:
    Defaults passprompt = "${builtins.fromJSON ''"\u0007"''}[sudo] password for %p: "
  '';

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Enable Flatpak service and portal integration
  services.flatpak.enable = true;

  systemd = {
    settings.Manager.DefaultTimeoutStopSec = "10s";
    user.settings.Manager.DefaultTimeoutStopSec = "10s";
  };

  system.stateVersion = "26.05"; # DO NOT CHANGE THIS!
}

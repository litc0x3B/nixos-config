{
  pkgs,
  ...
}:

{
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];

  boot = {
    zswap.enable = true;

    plymouth = {
      enable = true;
      theme = "nixos-mac-style";
      themePackages = [
        (pkgs.callPackage ./mac-style-plymouth { })
      ];
    };

    # Enable "Silent boot"
    consoleLogLevel = 3;
    # initrd.verbose = false;
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
      "fbcon=nodefer"
      "vt.global_cursor_default=0"
    ];

    # Hide the OS choice for bootloaders.
    # It's still possible to open the bootloader list by pressing any key
    # It will just not appear on screen unless a key is pressed
    loader.timeout = 0;
  };
}

{
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./disko-config.nix
    ./sunshine.nix
  ];

  # Загрузчик UEFI (systemd-boot)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Прошивки для Wi-Fi, Bluetooth и Realtek оборудования
  hardware.enableRedistributableFirmware = true;

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Видеокарта NVIDIA (GTX 1060 / Pascal)
  services.xserver.videoDrivers = [ "nvidia" ];

  # Using cachyos signed kernel
  cachyos-eac.enable = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      nvidia-vaapi-driver
    ];
  };

  hardware.nvidia = {
    # Режимы KMS для Wayland / Niri
    modesetting.enable = true;

    powerManagement.enable = false;
    powerManagement.finegrained = false;

    # Для Pascal (GTX 1060) и старше открытые модули ядра не поддерживаются
    open = false;

    # package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };

  # Early KMS: загрузка драйвера NVIDIA в initrd для Plymouth
  boot.initrd.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_uvm"
    "nvidia_drm"
  ];

  boot.kernelParams = [
    # "nvidia-drm.modeset=1"
    # "nvidia-drm.fbdev=1"
  ];

  # Переменные окружения для Wayland / Niri
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };

  # Отключение аппаратного sidetone (мониторинга микрофона) для гарнитуры fifine H13 Chat:
  # 1. soft-mixer исключает регулировку аппаратных микшеров чипа при изменении громкости в PipeWire
  services.pipewire.wireplumber.extraConfig."10-fifine-soft-mixer" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          {
            "device.name" = "alsa_card.usb-MV-SILICON_fifine_H13_Chat_20190808-00";
          }
        ];
        actions = {
          update-props = {
            "api.alsa.soft-mixer" = true;
          };
        };
      }
    ];
  };

  # 2. Выключение свитча и сброс громкости sidetone при инициализации звуковой карты udev
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="sound", KERNEL=="controlC*", ATTRS{idVendor}=="3142", ATTRS{idProduct}=="0021", RUN+="${pkgs.alsa-utils}/bin/amixer -c %n cset numid=3 off", RUN+="${pkgs.alsa-utils}/bin/amixer -c %n cset numid=4 0"
  '';

  # Поддержка файловой системы NTFS
  boot.supportedFilesystems = [ "ntfs" ];

  # Закрепление имён сетевых интерфейсов по MAC-адресу, чтобы сдвиг PCI-шин не менял wlp9s0/wlp10s0 и enp10s0/enp11s0
  systemd.network.links = {
    "10-wifi" = {
      matchConfig.PermanentMACAddress = "dc:56:7b:2b:fd:a3";
      linkConfig.Name = "wlp9s0";
    };
    "10-ethernet" = {
      matchConfig.PermanentMACAddress = "9c:6b:00:c1:48:34";
      linkConfig.Name = "enp10s0";
    };
  };

  # Автоматическое монтирование жесткого диска 1TB
  fileSystems."/mnt/storage" = {
    label = "hdd-old";
    fsType = "ext4";
    options = [ 
      "defaults"
      "errors=remount-ro,nofail"
      "nofail"
      "x-gvfs-show"
    ];
  };

  fileSystems."/mnt/storage2" = {
    label = "hdd-new";
    fsType = "ext4";
    options = [ 
      "defaults"
      "errors=remount-ro,nofail"
      "nofail"
      "x-gvfs-show"
    ];
  };


  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
  };


  # zram вместо zswap + резервный swapfile на диске с низким приоритетом
  boot.zswap.enable = lib.mkForce false;

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 30;
    priority = 100;
  };

  swapDevices = lib.mkForce [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];

  boot.kernel.sysctl = {
    "vm.swappiness" = 15;
    "vm.vfs_cache_pressure" = 150;
    "vm.page-cluster" = 0;
  };

  # nix.settings.cores = 4;

  # Дополнительные настройки Home Manager для хоста litc-nixos-desktop
  home-manager.users.litc = import ./home;
}

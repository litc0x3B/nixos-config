{
  description = "My NixOS Flake Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-unfree.url = "github:NixOS/nixpkgs/0d9e9b832d03ac387417e16ce1febf73b2e631e1";

    umbriel.url = "github:noctalia-dev/umbriel/cachix";

    appinix = {
      url = "github:litc0x3B/appinix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    recomplauncher = {
      url = "github:elripalda/RecompLauncher";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sda-qt6 = {
      url = "github:Tenshou170/selectdefaultapplication-Qt6";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # chromium-webapps.url = "github:chobbledotcom/nix-chromium-webapps";
    # chromium-webapps.inputs.nixpkgs.follows = "nixpkgs";
    #
    app-manager.url = "github:kem-a/AppManager";

    uruntime = {
      url = "file+https://github.com/VHSgunzo/uruntime/releases/latest/download/uruntime-appimage-dwarfs-lite-x86_64";
      flake = false;
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
    };
    nix-alien = {
      url = "github:thiagokokada/nix-alien";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rc-sync = {
      url = "github:litc0x3B/rc-sync";
      # url = "git+file:///home/litc/Projects/rc-sync";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    niri-utils = {
      url = "github:lazaroofarrill/niri-utils";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    qtengine = {
      url = "github:kossLAN/qtengine";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    # nix-craftapps = {
    #   url = "github:olafkfreund/nix-craftapps";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    #
    nixpkgs-agy.url = "github:NixOS/nixpkgs/nixos-unstable/";
    agypatch.url = "github:QNIX-Dev/eligibility-antigravity-patcher/main";
    agypatch.flake = false;
  };

  # nixConfig = {
  #   extra-substituters = [ "https://noctalia.cachix.org" ];
  #   extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
  # };

  outputs =
    {
      self,
      nixpkgs,
      disko,
      home-manager,
      nix-index-database,
      rc-sync,
      noctalia-greeter,
      qtengine,
      nix-flatpak,
      # nix-craftapps,
      ...
    }@inputs:
    let
      myConfig = { hostName }: rec {
        # TODO: сделать кастумизируемое имя пользователя
        # Вообще это скорее всего можно сделать через опции, а не колхозить свой cfg
        basePath = "/home/litc/Nixos";
        homePath = "home";
        hostHomePath = "hosts/${hostName}/home";
        fullHomePath = "${basePath}/${homePath}";
        fullHostHomePath = "${basePath}/${hostHomePath}";
        commonLibs = import ./system/common-libs.nix;
        inherit hostName;
      };

      shared-modules = [
        ./configuration.nix
        # nix-craftapps.nixosModules.default
        disko.nixosModules.default
        noctalia-greeter.nixosModules.default
        qtengine.nixosModules.default
        home-manager.nixosModules.home-manager
        inputs.noctalia.nixosModules.default
        inputs.umbriel.nixosModules.default
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.litc = import ./home;
          home-manager.backupFileExtension = "backup";

          home-manager.sharedModules = [
            nix-index-database.homeModules.default
            rc-sync.homeManagerModules.default
            nix-flatpak.homeManagerModules.nix-flatpak
            inputs.umbriel.homeModules.default
            inputs.appinix.homeModules.default
            # inputs.chromium-webapps.homeManagerModules.default
            { programs.nix-index-database.comma.enable = true; }
          ];
        }
      ];

      mkHost =
        hostName: system:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit
              inputs
              self
              ;
            myConfig = myConfig { inherit hostName; };
          };
          modules = [
            ./hosts/${hostName}
            {
              networking.hostName = hostName;
              home-manager.extraSpecialArgs = {
                inherit inputs self;
                myConfig = myConfig { inherit hostName; };
              };
            }
          ]
          ++ shared-modules;
        };
    in
    {
      nixosConfigurations = {
        litc-nixos-vm = mkHost "litc-nixos-vm" "x86_64-linux";
        litc-nixos-laptop = mkHost "litc-nixos-laptop" "x86_64-linux";
        litc-nixos-desktop = mkHost "litc-nixos-desktop" "x86_64-linux";
      };
    };
}

{
  inputs,
  ...
}:

{
  nixpkgs.config.allowUnfree = true;

  environment.variables = {
    NIXPKGS_ALLOW_UNFREE = 1;
  };

  nixpkgs.overlays = [
    inputs.nur.overlays.default
    (
      final: prev:
      let
        mkExtraPkgs =
          flakeInput:
          import flakeInput {
            system = prev.stdenv.hostPlatform.system;
            config = { inherit (prev.config) allowUnfree; };
          };
      in
      {
        niri-window-pin = inputs.niri-utils.packages.${prev.stdenv.hostPlatform.system}.niri-window-pin;
        unfree = mkExtraPkgs inputs.nixpkgs-unfree;
        agy = mkExtraPkgs inputs.nixpkgs-agy;
        unstable = mkExtraPkgs inputs.nixpkgs-unstable;
      }
    )
    inputs.rc-sync.overlays.default
    inputs.nix-alien.overlays.default
    (final: prev: {
      antigravity-cli = final.callPackage ./agy-patched.nix {
        pkgs = final.agy;
        agypatch = inputs.agypatch;
      };
      antigravity-hub = final.callPackage ./agy-hub-patched.nix {
        pkgs = final.agy;
        agypatch = inputs.agypatch;
      };
    })
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      # "@wheel"
    ];
    extra-substituters = [
      "https://noctalia.cachix.org"
      # "https://sda-qt6.cachix.org"
    ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      # "sda-qt6.cachix.org-1:f+mZPJwYQKpzaAdGWj2DfdHV5uEjnYx1ZoAWfZfEGoA="
    ];
  };

  nix =
  {
    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";
  };

  documentation = {
    nixos.enable = false;
    man.enable = true;
    info.enable = false;
    doc.enable = false;
  };
}

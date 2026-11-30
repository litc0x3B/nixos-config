{ pkgs, recomplauncherFlake }:
let
  system = pkgs.stdenv.hostPlatform.system;
  recomplauncher-patched = recomplauncherFlake.packages.${system}.recomplauncher-unwrapped.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src-tauri/src/plain.rs \
        --replace-fail 'const WINDOWS_DRIVES: [&str; 7] = ["exfat", "vfat", "msdos", "fat", "ntfs", "ntfs3", "fuseblk"];' \
                       'const WINDOWS_DRIVES: [&str; 0] = [];'
    '';
  });
in
pkgs.callPackage "${recomplauncherFlake}/packaging/nix/fhs.nix" {
  recomplauncher-unwrapped = recomplauncher-patched;
}

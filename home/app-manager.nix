{
  pkgs,
  myConfig,
  lib,
  inputs,
  ...
}:
let
  app-manager = inputs.app-manager.packages.${pkgs.stdenv.hostPlatform.system}.default;
  app-manager-fhs = pkgs.buildFHSEnv {
    name = "app-manager-fhs";
    executableName = "app-manager";
    targetPkgs = myConfig.commonLibs;
    runScript = lib.getExe app-manager;
    extraInstallCommands = ''
      mkdir -p $out/share/applications
      substitute ${app-manager}/share/applications/com.github.AppManager.desktop $out/share/applications/com.github.AppManager.desktop \
      --replace-fail "Exec=${lib.getExe app-manager} %u" "Exec=$out/bin/app-manager %u" \
      --replace-fail "TryExec=${lib.getExe app-manager}" "TryExec=$out/bin/app-manager"
      install -D -m 444 ${app-manager}/share/icons/hicolor/scalable/apps/com.github.AppManager.svg $out/share/icons/hicolor/scalable/apps/com.github.AppManager.svg
    '';
  };
in
{
  # home.packages = [ app-manager ];
}

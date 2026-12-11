{ lib, pkgs, osConfig, ... }:
let
  # Wait for xdg-desktop-portal to register GlobalShortcuts before starting Definer.
  definerAutostart = pkgs.writeShellScript "definer-autostart" ''
    i=0
    until ${lib.getExe' pkgs.systemd "busctl"} --user get-property \
      org.freedesktop.portal.Desktop \
      /org/freedesktop/portal/desktop \
      org.freedesktop.portal.GlobalShortcuts \
      version >/dev/null 2>&1 || [ "$i" -ge 30 ]; do
      ${lib.getExe' pkgs.coreutils "sleep"} 0.2
      i=$((i + 1))
    done

    exec definer --launch-at-startup "$@"
  '';
in
{
  # xdg.configFile."autostart/vesktop.desktop".text = ''
  #   [Desktop Entry]
  #   Type=Application
  #   Name=Vesktop
  #   Exec=${lib.getExe pkgs.vesktop} --start-minimized %U
  # '';

  xdg.configFile."autostart/steam.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Steam
    Exec=${lib.getExe osConfig.programs.steam.package} -silent %U
  '';

  xdg.configFile."autostart/com.lumetrium.definer.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Definer
    Exec=sh -c "sleep 5 && definer --launch-at-startup"
  '';
}

{lib, pkgs, ...}:
{
  xdg.configFile."autostart/vesktop.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Vesktop
    Exec=${lib.getExe pkgs.vesktop} --start-minimized %U
  '';

  xdg.configFile."autostart/steam.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Vesktop
    Exec=${lib.getExe pkgs.steam} -silent %U

  '';
  xdg.configFile."autostart/com.lumetrium.definer.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Definer
    Exec=definer --launch-at-startup %U
  '';
}

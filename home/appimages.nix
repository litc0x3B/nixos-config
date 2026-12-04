# example
# warp-terminal = {
#   url = "https://app.warp.dev/get_warp?package=appimage";
#   # Replace with a real hash for the URL above (SRI or base32)
#   hash = "sha256-REPLACE_ME";
#   binName = "warp-terminal";
#   # optional: extra runtime libs
#   # extraPkgs = with pkgs; [ libsecret gtk3 ];
#   # optional: source a profile snippet before running
#   # profile = '' export MY_FLAG=1 '';
# };


{pkgs, ...}:
let
  manualPackages = {
    definer = {pkgs, ...}:
      let
        pname = "definer";
        version = "0.5.2";
        desktopEntry = "com.lumetrium.definer.desktop";
        src = pkgs.fetchurl {
          url = "https://github.com/lumetrium/definer/releases/download/v${version}-definer-desktop-prod/Definer-${version}-linux-x64.AppImage";
          hash = "sha256:556f5fa2c659d1eebe4d493e7b65c50b939a2c33010defff364533b24d451128";
        };
      in
      pkgs.appimageTools.wrapType2 {
        inherit pname version src;

        extraInstallCommands = ''
          install -m 444 -D ${pkgs.appimageTools.extract { inherit pname version src; }}/${desktopEntry} $out/share/applications/${desktopEntry}
          install -m 444 -D ${pkgs.appimageTools.extract { inherit pname version src; }}/${pname}.png $out/share/pixmaps/${pname}.png
          substituteInPlace $out/share/applications/${desktopEntry} \
            --replace-fail 'Exec=AppRun %U' "Exec=${pname} %U"
        '';

        extraPkgs = pkgs: with pkgs; [
          # Add extra runtime libs if the app complains about missing shared objects
        ];
      };
  };
in
{
  programs.wrappimage = {
    enable = true;
    apps = {
      live-translator = rec {
        version = "0.0.1";
        url = "https://github.com/jacknight/live-translator/releases/download/v${version}/live-translator-companion-${version}-linux-x86_64.AppImage";
        hash = "sha256:61f96b812c4eb26858cb56c8a3a318ccbfda98682422ed73e8d204be255a9ff4";
      };
    };
  };
  home.packages = [
    (pkgs.callPackage manualPackages.definer {})
  ];
}

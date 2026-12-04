{ pkgs, lib, ... }:
let
  mkAppImage =
    {
      pname,
      version ? "latest",
      url ? null,
      hash ? null,
      src ? pkgs.fetchurl {
        inherit url hash;
      },
      extraPkgs ? (_: [ ]),
      profile ? "",
      desktopFile ? null,
      icon ? null,
      extraInstallCommands ? "",
    }:
    let
      contents = pkgs.appimageTools.extract {
        inherit pname version src;
      };

      extractDesktopCmd = lib.escapeShellArgs (
        [
          (lib.getExe pkgs.python3)
          ./appimage-desktop-extract.py
          "--contents"
          (toString contents)
          "--pname"
          pname
        ]
        ++ lib.optionals (desktopFile != null) [
          "--desktop-file"
          desktopFile
        ]
        ++ lib.optionals (icon != null) [
          "--icon"
          (toString icon)
        ]
      );
    in
    pkgs.appimageTools.wrapType2 {
      inherit
        pname
        version
        src
        extraPkgs
        profile
        ;

      extraInstallCommands = ''
        ${extractDesktopCmd} --out "$out"
        ${extraInstallCommands}
      '';
    };

  apps = [
    (mkAppImage rec {
      pname = "definer";
      version = "0.5.2";
      url = "https://github.com/lumetrium/definer/releases/download/v${version}-definer-desktop-prod/Definer-${version}-linux-x64.AppImage";
      hash = "sha256:556f5fa2c659d1eebe4d493e7b65c50b939a2c33010defff364533b24d451128";
    })

    (mkAppImage rec {
      pname = "live-translator";
      version = "0.0.1";
      url = "https://github.com/jacknight/live-translator/releases/download/v${version}/live-translator-companion-${version}-linux-x86_64.AppImage";
      hash = "sha256:61f96b812c4eb26858cb56c8a3a318ccbfda98682422ed73e8d204be255a9ff4";
    })
  ];
in
{
  home.packages = apps;
}

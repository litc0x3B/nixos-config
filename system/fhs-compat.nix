{ pkgs, inputs, myConfig, ... }:
let
  # Общий набор библиотек для не-Nix бинарников (используется и nix-ld, и appimage-run)
  commonLibraries = myConfig.commonLibs;


  baseAppimageRun = pkgs.appimage-run.override {
    extraPkgs = commonLibraries;
  };

  # Статический рантайм для DwarFS AppImage без байтов AI\x02 (чтобы не триггерить binfmt)
  uruntime = pkgs.runCommand "uruntime" { } ''
    mkdir -p $out/bin
    cp ${inputs.uruntime} $out/bin/uruntime
    chmod +wx $out/bin/uruntime
    # Зануляем AI\x02 (байты 8..10), чтобы binfmt_misc не вызывал обёртку рекурсивно
    printf '\x00\x00\x00' | dd of=$out/bin/uruntime bs=1 seek=8 count=3 conv=notrunc status=none
    chmod -w $out/bin/uruntime
  '';

  appimageWrapper = pkgs.writeShellScriptBin "appimage-run" ''
    set -e

    ORIG_ARGS=("$@")

    while getopts "x:w:dh" opt 2>/dev/null; do
      case "$opt" in
        d) set -x ;;
        *) ;;
      esac
    done
    shift "$((OPTIND - 1))"

    APPIMAGE="$1"
    shift 2>/dev/null || true

    is_dwarfs=0
    if [[ -n "$APPIMAGE" && -f "$APPIMAGE" ]]; then
      if [[ "$(${pkgs.coreutils}/bin/head -c 4 "$APPIMAGE" 2>/dev/null)" == $'\x7fELF' ]]; then
        offset=$(LC_ALL=C ${pkgs.binutils-unwrapped}/bin/readelf -h "$APPIMAGE" 2>/dev/null | ${pkgs.gawk}/bin/awk -F: '
          /Start of section headers/  { gsub(/[^0-9]/, "", $2); shoff = $2 }
          /Size of section headers/   { gsub(/[^0-9]/, "", $2); shent = $2 }
          /Number of section headers/ { gsub(/[^0-9]/, "", $2); shnum = $2 }
          END { if (shoff && shent && shnum) print shoff + shent * shnum }
        ')
        if [[ -n "$offset" && "$offset" -gt 0 ]]; then
          magic=$(${pkgs.coreutils}/bin/dd if="$APPIMAGE" iflag=skip_bytes skip="$offset" bs=6 count=1 2>/dev/null | ${pkgs.coreutils}/bin/tr -d '\0' || true)
          if [[ "$magic" == "DWARFS" ]]; then
            is_dwarfs=1
          elif [[ "$magic" == hsqs* ]]; then
            sqsh_bytes=$(${pkgs.coreutils}/bin/od -An -tu8 -j $((offset + 40)) -N 8 "$APPIMAGE" 2>/dev/null | ${pkgs.coreutils}/bin/tr -d ' \n')
            if [[ -n "$sqsh_bytes" && "$sqsh_bytes" -gt 0 ]]; then
              if ${pkgs.coreutils}/bin/dd if="$APPIMAGE" iflag=skip_bytes skip=$((offset + sqsh_bytes)) bs=65536 count=8 2>/dev/null | LC_ALL=C ${pkgs.gnugrep}/bin/grep -qaE $'DWARFS[\x01\x02]'; then
                is_dwarfs=1
              fi
            fi
          fi
        fi
      fi
    fi

    if [[ "$is_dwarfs" -eq 1 ]]; then
      REAL_APPIMAGE="$(${pkgs.coreutils}/bin/realpath "$APPIMAGE")"
      export TARGET_APPIMAGE="$REAL_APPIMAGE"
      exec -a "$REAL_APPIMAGE" ${uruntime}/bin/uruntime "$@"
    else
      unset TARGET_APPIMAGE
      exec ${baseAppimageRun}/bin/appimage-run "''${ORIG_ARGS[@]}"
    fi
  '';
in
{
  programs.nix-ld = {
    enable = true;
    libraries = commonLibraries pkgs;
  };

  services.envfs.enable = true;

  programs.appimage = {
    enable = true;
    # binfmt = true;
    # package =
    #   (pkgs.symlinkJoin {
    #     name = "appimage-run";
    #     paths = [
    #       appimageWrapper
    #       baseAppimageRun
    #     ];
    #   })
    #   // {
    #     meta.mainProgram = "appimage-run";
    #   };
  };

  # Автоматическая очистка старых кэшей appimage-run (если к ним не обращались более 14 дней)
  systemd.user.tmpfiles.rules = [
    "d %C/appimage-run 0755 - - 14d"
  ];
}

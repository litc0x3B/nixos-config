{ pkgs, ... }:
let
  # Общий набор библиотек для не-Nix бинарников (используется и nix-ld, и appimage-run)
  commonLibraries =
    pkgs:
    with pkgs;
    [
      zlib
      zstd
      stdenv.cc.cc
      curl
      openssl
      attr
      libssh
      bzip2
      libxml2
      acl
      libsodium
      util-linux
      xz
      systemd

      # My (Their) own additions
      libxcomposite
      libxtst
      libxrandr
      libxext
      libx11
      libxfixes
      libGL
      libva
      pipewire
      libxcb
      libxdamage
      libxshmfence
      libxxf86vm
      libelf

      # Required
      glib

      # Inspired by steam
      # https://github.com/NixOS/nixpkgs/blob/master/pkgs/by-name/st/steam/package.nix#L36-L85
      networkmanager
      vulkan-loader
      libgbm
      libdrm
      libxcrypt
      coreutils
      pciutils
      zenity
      # glibc_multi.bin # Seems to cause issue in ARM

      # Without these it silently fails
      libxinerama
      libxcursor
      libxrender
      libxscrnsaver
      libxi
      libsm
      libice
      nspr
      nss
      cups
      libcap
      SDL2
      libusb1
      dbus-glib
      ffmpeg
      # Only libraries are needed from those two
      libudev0-shim

      # needed to run unity
      gtk3
      icu
      libnotify
      gsettings-desktop-schemas

      # Verified games requirements
      libxt
      libxmu
      libogg
      libvorbis
      SDL
      SDL2_image
      glew_1_10
      libidn
      tbb

      # Other things from runtime
      flac
      freeglut
      libjpeg
      libpng
      libsamplerate
      libmikmod
      libtheora
      libtiff
      pixman
      speex
      SDL_image
      SDL_ttf
      SDL_mixer
      SDL2_ttf
      SDL2_mixer
      libcaca
      libcanberra
      libgcrypt
      libvpx
      librsvg
      libxft
      libvdpau

      # Some more libraries that I needed to run programs
      pango
      cairo
      atk
      gdk-pixbuf
      fontconfig
      freetype
      dbus
      alsa-lib
      expat
      # for blender
      libxkbcommon

      libxcrypt-legacy # For natron
      libGLU # For natron

      # Appimages need fuse
      fuse
      e2fsprogs

      # darktable nightly AppImage
      gmp

      # RapidRaw
      harfbuzz
      libgpg-error
      fribidi
      # https://github.com/nix-community/nix-ld/issues/95#issuecomment-3041993870
      (runCommand "librsvg" { } ''
        mkdir -p $out/lib/gdk-pixbuf-2.0/2.10.0/loaders
        ln -s "${librsvg}/lib/gdk-pixbuf-2.0/2.10.0/loaders/libpixbufloader_svg.so" "$out/lib/libpixbufloader-svg.so"
      '')

      # pdfmastereditor
      sane-backends
      pkcs11helper

      # Qt6 requires this (e.g. used in zxlive)
      libpulseaudio
      krb5
      libxcb-cursor
      libxcb-wm
      libxcb-util
      libxcb-image
      libxcb-keysyms
      libxcb-render-util
      stdenv.cc.cc.lib

      openal
      binutils
    ]
    ++ (pkgs.appimageTools.defaultFhsEnvArgs.multiPkgs pkgs);

  baseAppimageRun = pkgs.appimage-run.override {
    extraPkgs = commonLibraries;
  };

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
        offset=$(${pkgs.binutils-unwrapped}/bin/readelf -h "$APPIMAGE" 2>/dev/null | ${pkgs.gawk}/bin/awk 'NR==13{e_shoff=$5} NR==18{e_shentsize=$5} NR==19{e_shnum=$5} END{print e_shoff+e_shentsize*e_shnum}')
        if [[ -n "$offset" && "$offset" -gt 0 ]]; then
          magic=$(${pkgs.coreutils}/bin/dd if="$APPIMAGE" bs=1 skip="$offset" count=6 2>/dev/null || true)
          if [[ "$magic" == "DWARFS" ]]; then
            is_dwarfs=1
          fi
        fi
      fi
    fi

    if [[ "$is_dwarfs" -eq 1 ]]; then
      CACHE_DIR="''${XDG_CACHE_HOME:-$HOME/.cache}/dwarfs-run"
      mkdir -p "$CACHE_DIR"
      stat_key=$(${pkgs.coreutils}/bin/stat -c '%d_%i_%Y_%s' "$APPIMAGE")
      target_bin="$CACHE_DIR/$stat_key"

      if [[ ! -f "$target_bin" ]]; then
        tmp_target="''${target_bin}.tmp.$$"
        cp "$APPIMAGE" "$tmp_target"
        # Zero out bytes 8..10 (AI\x02 magic) to prevent recursive binfmt matching
        printf '\x00\x00\x00' | ${pkgs.coreutils}/bin/dd of="$tmp_target" bs=1 seek=8 count=3 conv=notrunc 2>/dev/null
        chmod +x "$tmp_target"
        mv -f "$tmp_target" "$target_bin"
      fi

      export APPIMAGE="$(${pkgs.coreutils}/bin/realpath "$APPIMAGE")"
      exec -a "$APPIMAGE" "$target_bin" "$@"
    else
      exec ${baseAppimageRun}/bin/appimage-run "''${ORIG_ARGS[@]}"
    fi
  '';
in
{
  programs.nix-ld = {
    enable = true;
    libraries = commonLibraries pkgs;
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
    package =
      (pkgs.symlinkJoin {
        name = "appimage-run";
        paths = [
          appimageWrapper
          baseAppimageRun
        ];
      })
      // {
        meta.mainProgram = "appimage-run";
      };
  };

  # Автоматическая очистка старых кэшей (если к ним не обращались более 14 дней)
  systemd.user.tmpfiles.rules = [
    "d %C/dwarfs-run 0755 - - 14d"
    "d %C/appimage-run 0755 - - 14d"
  ];
}

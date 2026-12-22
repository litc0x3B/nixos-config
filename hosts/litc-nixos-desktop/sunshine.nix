{
  config,
  lib,
  pkgs,
  ...
}:
let
  steamBin = lib.getExe config.programs.steam.package;
  gamescopeBin = lib.getExe pkgs.gamescope;

  # Lifecycle script for Umbriel's virtual "sunshine" output.
  # Compatible with Umbriel in nixos-26.11 (`output` field on windows and
  # positional workspace index with `--output` selector).
  umbrielOutputScript = pkgs.writeShellApplication {
    name = "umbriel-output";
    runtimeInputs = [
      config.programs.umbriel.package
      pkgs.jq
      pkgs.coreutils
    ];
    text = ''
      name="sunshine"

      case "''${1:-}" in
        create)
          umbriel output-destroy "$name" >/dev/null 2>&1 || true
          umbriel output-create "$name" \
            "''${SUNSHINE_CLIENT_WIDTH:-1920}x''${SUNSHINE_CLIENT_HEIGHT:-1080}@''${SUNSHINE_CLIENT_FPS:-60}" >/dev/null
          ;;
        remove)
          # Wait up to 5s for windows on the virtual output to close so they do
          # not briefly appear on a physical monitor when the output disappears.
          i=0
          while [ "$i" -lt 25 ]; do
            left="$(umbriel windows --json 2>/dev/null |
              jq --arg out "$name" '[.[] | select(.output == $out)] | length' 2>/dev/null || echo 0)"
            [ "$left" = 0 ] && break
            sleep 0.2
            i=$((i + 1))
          done

          # Explicitly move any leftover windows off the virtual output so
          # Umbriel drops the memory of "sunshine" being their home output.
          target_info="$(umbriel workspaces --json 2>/dev/null |
            jq -r --arg out "$name" '
              [.[] | select(.output != $out and .active)]
              | (map(select(.focused)) + .)
              | first // empty
              | "\(.index)\t\(.output)"
            ' 2>/dev/null || true)"

          if [ -n "$target_info" ]; then
            IFS=$'\t' read -r target_index target_output <<<"$target_info"
            while IFS= read -r id; do
              [ -n "$id" ] || continue
              umbriel msg window-focus "$id" >/dev/null 2>&1 || true
              umbriel msg window-move-to-workspace-silent \
                "$target_index" --output "$target_output" >/dev/null 2>&1 || true
            done < <(umbriel windows --json 2>/dev/null |
              jq -r --arg out "$name" '.[] | select(.output == $out and .id != "") | .id' 2>/dev/null || true)
          fi

          umbriel output-destroy "$name" >/dev/null 2>&1 || true
          ;;
        *)
          echo "Usage: umbriel-output {create|remove}" >&2
          exit 1
          ;;
      esac
    '';
  };

  # Coordinates Steam single-instance handling around a Gamescope stream:
  # records whether desktop Steam was running, shuts it down cleanly before
  # starting Gamescope, and restores `steam -silent` afterwards if needed.
  sunshineSteamSession = pkgs.writeShellApplication {
    name = "sunshine-steam-session";
    runtimeInputs = [
      config.programs.umbriel.package
      pkgs.jq
      pkgs.procps
      pkgs.coreutils
      pkgs.systemd
    ];
    text = ''
      state_dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      state_file="$state_dir/sunshine-steam-was-running"
      steam_bin="${steamBin}"
      gamescope_bin="${gamescopeBin}"

      steam_running() {
        if [ -f "$HOME/.steam/steam.pid" ]; then
          local pid
          pid="$(cat "$HOME/.steam/steam.pid" 2>/dev/null || true)"
          if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
            return 0
          fi
        fi
        pgrep -u "$(id -u)" -x steam >/dev/null 2>&1
      }

      lutris_running() {
        pgrep -u "$(id -u)" -f '/\.lutris-wrapped([[:space:]]|$)' >/dev/null 2>&1
      }

      wait_exit() {
        local check_fn="$1"
        local max_steps="$2"
        local i=0
        while [ "$i" -lt "$max_steps" ]; do
          if ! "$check_fn"; then
            return 0
          fi
          sleep 0.2
          i=$((i + 1))
        done
        return 1
      }

      stop_steam() {
        "$steam_bin" -shutdown >/dev/null 2>&1 || true
        if wait_exit steam_running 75; then
          return 0
        fi
        pkill -TERM -u "$(id -u)" -x steam >/dev/null 2>&1 || true
        if wait_exit steam_running 25; then
          return 0
        fi
        pkill -KILL -u "$(id -u)" -x steam >/dev/null 2>&1 || true
        wait_exit steam_running 10 || true
      }

      stop_lutris() {
        if ! lutris_running; then
          return 0
        fi
        pkill -TERM -u "$(id -u)" -f '/\.lutris-wrapped([[:space:]]|$)' >/dev/null 2>&1 || true
        if wait_exit lutris_running 25; then
          return 0
        fi
        pkill -KILL -u "$(id -u)" -f '/\.lutris-wrapped([[:space:]]|$)' >/dev/null 2>&1 || true
        wait_exit lutris_running 10 || true
      }

      case "''${1:-}" in
        prepare)
          mkdir -p "$state_dir"
          rm -f "$state_file"
          if steam_running; then
            touch "$state_file"
            stop_steam
          fi
          stop_lutris
          ;;
        run)
          # Focus and warp the cursor into Gamescope once Umbriel maps its window.
          (
            i=0
            while [ "$i" -lt 50 ]; do
              id="$(umbriel windows --json 2>/dev/null |
                jq -r '.[] | select(.app_id == "gamescope" and .id != "") | .id' 2>/dev/null |
                head -n 1 || true)"
              if [ -n "$id" ]; then
                umbriel msg window-focus-warp "$id" >/dev/null 2>&1 || true
                break
              fi
              sleep 0.2
              i=$((i + 1))
            done
          ) &
          exec "$gamescope_bin" -f -e \
            -W "''${SUNSHINE_CLIENT_WIDTH:-1920}" \
            -H "''${SUNSHINE_CLIENT_HEIGHT:-1080}" \
            -r "''${SUNSHINE_CLIENT_FPS:-60}" \
            --backend wayland \
            --force-grab-cursor \
            -- "$steam_bin" -gamepadui -pipewire-dmabuf
          ;;
        restore)
          # Wait briefly for Steam inside Gamescope to finish exiting so
          # `steam -silent` does not attach to a dying single-instance pipe.
          if ! wait_exit steam_running 25; then
            stop_steam
          fi
          if [ -f "$state_file" ]; then
            rm -f "$state_file"
            if ! steam_running; then
              # Launch via transient systemd unit so Sunshine does not track
              # stdout/cgroup lifetime of the restored background Steam client.
              systemd-run --user --no-block --quiet --collect -- "$steam_bin" -silent
            fi
          fi
          ;;
        *)
          echo "Usage: sunshine-steam-session {prepare|run|restore}" >&2
          exit 1
          ;;
      esac
    '';
  };
in
{
  services.sunshine = {
    enable = true;
    # GTX 1060 (Pascal) on legacy_580 requires CUDA 12.x; default nixpkgs
    # cudaPackages (13.5) dropped Pascal support and needs a newer driver.
    package = pkgs.sunshine.override {
      cudaSupport = true;
      cudaPackages = pkgs.cudaPackages_12;
    };
    openFirewall = true;

    settings = {
      capture = "wlr";
      encoder = "nvenc";
      output_name = "sunshine";
      global_prep_cmd = builtins.toJSON [
        {
          do = "${lib.getExe umbrielOutputScript} create";
          undo = "${lib.getExe umbrielOutputScript} remove";
        }
      ];
    };

    applications.apps = [
      {
        name = "Steam Big Picture (Gamescope)";
        cmd = "${lib.getExe sunshineSteamSession} run";
        prep-cmd = [
          {
            do = "${lib.getExe sunshineSteamSession} prepare";
            undo = "${lib.getExe sunshineSteamSession} restore";
          }
        ];
        image-path = "steam.png";
      }
    ];
  };
}

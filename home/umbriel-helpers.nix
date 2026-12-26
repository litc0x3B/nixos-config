{ pkgs, ... }:
let
  umbriel-layout-menu = pkgs.writeShellApplication {
    name = "umbriel-layout-menu";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      active_panel="$(noctalia msg status 2>/dev/null | jq -r '.activePanelId // empty' || true)"
      if [[ "$active_panel" == "launcher" ]]; then
        exec noctalia msg panel-close launcher
      fi

      current_layout="$(umbriel workspaces --json 2>/dev/null | jq -r '[.[] | select(.focused) | .layout][0] // empty' || true)"

      prompt="Layout"
      if [[ -n "$current_layout" ]]; then
        prompt="Layout ($current_layout)"
      fi

      selection="$(
        printf '%s\n' \
          $'scrolling\tColumns in a scrolling strip' \
          $'dwindle\tBinary split tiles' \
          $'master\tMaster area with side stack' \
          $'stacking\tFreeform overlapping windows' \
        | noctalia dmenu -p "$prompt"
      )" || exit 0

      layout="''${selection%%$'\t'*}"

      case "$layout" in
        scrolling|dwindle|master|stacking)
          exec umbriel msg workspace-set-layout "$layout"
          ;;
        *)
          exit 1
          ;;
      esac
    '';
  };
  umbriel-window-toggle = pkgs.writeShellApplication {
    name = "umbriel-window-toggle";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      mode="''${1:-}"
      case "$mode" in
        float|pin) ;;
        *)
          echo "Usage: umbriel-window-toggle <float|pin>" >&2
          exit 2
          ;;
      esac

      focused_json="$(umbriel focused-window --json 2>/dev/null || true)"
      win_id="$(printf '%s' "$focused_json" | jq -r '.id // empty' 2>/dev/null || true)"
      if [[ -z "$win_id" ]]; then
        exit 0
      fi

      was_floating="$(printf '%s' "$focused_json" | jq -r '.floating // false')"
      ws_id="$(printf '%s' "$focused_json" | jq -r '.workspace // empty')"

      workspaces_json="$(umbriel workspaces --json 2>/dev/null || true)"
      layout=""
      if [[ -n "$ws_id" && -n "$workspaces_json" ]]; then
        layout="$(printf '%s' "$workspaces_json" | jq -r --arg ws "$ws_id" '[.[] | select(.id == $ws) | .layout][0] // empty' || true)"
      fi
      if [[ -z "$layout" && -n "$workspaces_json" ]]; then
        layout="$(printf '%s' "$workspaces_json" | jq -r '[.[] | select(.focused) | .layout][0] // empty' || true)"
      fi

      case "$mode" in
        float)
          umbriel msg window-toggle-floating
          ;;
        pin)
          umbriel msg window-toggle-pinned
          ;;
      esac

      if [[ "$was_floating" == "false" && "$layout" != "stacking" ]]; then
        now_floating="$(umbriel focused-window --json 2>/dev/null | jq -r '.floating // false' 2>/dev/null || true)"
        if [[ "$now_floating" == "true" ]]; then
          umbriel msg window-set-primary-extent 0.5
          umbriel msg window-set-secondary-extent 0.75
        fi
      fi
    '';
  };
in
{
  home.packages = [
    umbriel-layout-menu
    umbriel-window-toggle
  ];
}

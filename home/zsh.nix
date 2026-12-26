{ lib, pkgs, ... }:
{
  programs.zsh = {
    enable = true;
    oh-my-zsh = {
      enable = true;
      theme = "gnzh";
      # theme = "bullet-train";
      plugins = [ "virtualenv" ];
    };
    autosuggestion.enable = true;

    enableCompletion = true;

    syntaxHighlighting.enable = true;

    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
      {
        name = "zsh-nix-shell";
        file = "nix-shell.plugin.zsh";
        src = pkgs.fetchFromGitHub {
          owner = "chisui";
          repo = "zsh-nix-shell";
          rev = "v0.8.0";
          sha256 = "1lzrn0n4fxfcgg65v0qhnj7wnybybqzs4adz7xsrkgmcsr0ii8b7";
        };
      }
    ];

    shellAliases = {
      yazi = "y";
      nt = "$TERMINAL --detach --directory .";
    };

    initContent = lib.mkMerge [
      (lib.mkBefore "ZSH_DISABLE_COMPFIX=\"true\"") #зачем?
      ''
        # Сокращаем длинные пути в промпте темы gnzh
        PROMPT="''${PROMPT//\%\~/%(5~|%-1~/…/%3~|%4~)}"

        # 1. Сохраняем оригинальную функцию Oh My Zsh под именем _orig_virtualenv_prompt_info
        functions -c virtualenv_prompt_info _orig_virtualenv_prompt_info

        # 2. Переопределяем virtualenv_prompt_info
        virtualenv_prompt_info() {
          # Если мы внутри Distrobox, выводим имя контейнера
          if [[ -n "$CONTAINER_ID" ]]; then
            print -rn -- "%F{magenta}[distrobox: $CONTAINER_ID]%f "
          fi

          # Если мы внутри subshell Yazi, выводим индикатор
          if [[ -n "$YAZI_LEVEL" ]]; then
            if [[ "$YAZI_LEVEL" -gt 1 ]]; then
              print -rn -- "%F{cyan}[yazi: $YAZI_LEVEL]%f "
            else
              print -rn -- "%F{cyan}[yazi]%f "
            fi
          fi

          # Вызываем оригинальную функцию Oh My Zsh (для Python venv)
          _orig_virtualenv_prompt_info
        }

        # 3. Синхронизация текущей директории с Yazi при выходе из subshell
        if [[ -n "$YAZI_CWD_FILE" ]]; then
          zshexit() {
            pwd > "$YAZI_CWD_FILE"
          }
        fi

        eval "$(zoxide init zsh)"

        export MICRO_TRUECOLOR=1;

        zstyle ':completion:*:*' matcher-list 'm:{[:lower:]-}={[:upper:]_}' '+r:|[.]=**'

        flake-update-except() {
          if [[ $# -eq 0 ]]; then
            echo "Usage: flake-update-except <input1> [input2 ...]"
            return 1
          fi
          local ex_json
          ex_json=$(printf '%s\n' "$@" | jq -R . | jq -s .)
          local inputs
          inputs=($(nix flake metadata --json | jq -r --argjson ex "$ex_json" '.locks.nodes.root.inputs | keys[] | select(. as $k | $ex | index($k) | not)'))
          if [[ ''${#inputs[@]} -eq 0 ]]; then
            echo "No inputs left to update."
            return 1
          fi
          nix flake update "''${inputs[@]}"
        }
      ''
      (lib.mkAfter ''
        if [[ -n "$CONTAINER_ID" ]]; then
          unset -f command_not_found_handler
        fi
      '')
    ];

  };
}

{ ... }:
{
  home.sessionVariables = rec {
    TERMINAL = "kitty";
    EDITOR = "nvim";
    SUDO_EDITOR = EDITOR;
    # PROTON_ENABLE_WAYLAND = 1;
    #
    # Black square on xwayland-satellite
    # PROTON_USE_XALIA=0;
  };

  home.sessionPath = [ "$HOME/.local/bin" ];
}

{pkgs, lib, config, ...}:
let
  packages = pkgs: with pkgs; [
    dotnet-sdk_10
    # roslyn
    podman-compose
    devenv
    uv
  ];
  agy-bin-parent = ".gemini/bin";
  agy-bin-parent-full = "${config.home.homeDirectory}/${agy-bin-parent}";
in
{
  programs.vscode = {
    enable = true;
    # package = pkgs.vscode-fhsWithPackages packages;
    #
    package = pkgs.unstable.vscode;
  };

  home.packages = packages pkgs;
  # programs.zed-editor.package = pkgs.zed-editor.fhsWithPackages packages;
  programs.zed-editor.package = pkgs.zed-editor;



  # home.file."${agy-bin-parent}/agy".source = lib.getExe pkgs.antigravity-cli;
#   home.activation = {
#       # 1. Разблокируем папку после writeBoundary, но до создания симлинков
#       unlockTargetDir = lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
#         if [ -d ${lib.escapeShellArg agy-bin-parent-full} ]; then
#           run chmod u+w ${lib.escapeShellArg agy-bin-parent-full}
#         fi
#       '';
#
#       # 2. Запрещаем запись сразу после того, как Home Manager обновил симлинки
#       lockTargetDir = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
#         if [ -d ${lib.escapeShellArg agy-bin-parent-full} ]; then
#           run chmod a-w ${lib.escapeShellArg agy-bin-parent-full}
#         fi
#       '';
#     };
}

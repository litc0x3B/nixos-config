{ pkgs, ... }:
let
  tunWrapperName = "sing-box-tun";
  tunWrapperPath = "/run/wrappers/bin/${tunWrapperName}";

  # Grant CAP_NET_ADMIN/CAP_NET_RAW to a root-owned sing-box wrapper and bypass v2rayN's sudo prompt for TUN.
  v2raynPatched = pkgs.unfree.v2rayn.overrideAttrs (oldAttrs: {
    postPatch = (oldAttrs.postPatch or "") + ''
      substituteInPlace v2rayN/ServiceLib/ViewModels/StatusBarViewModel.cs \
        --replace-fail \
          '        else if (Utils.IsLinux())
              {
                  return AppManager.Instance.LinuxSudoPwd.IsNotEmpty();
              }' \
          '        else if (Utils.IsLinux())
              {
                  return File.Exists("${tunWrapperPath}")
                      || AppManager.Instance.LinuxSudoPwd.IsNotEmpty();
              }'

      substituteInPlace v2rayN/ServiceLib/Manager/CoreManager.cs \
        --replace-fail \
          '    private async Task<ProcessService?> RunProcess(CoreInfo? coreInfo, string configPath, bool displayLog, bool mayNeedSudo)
          {
              var fileName = CoreInfoManager.Instance.GetCoreExecFile(coreInfo, out var msg);
              if (fileName.IsNullOrEmpty())
              {
                  await UpdateFunc(false, msg);
                  return null;
              }

              try
              {
                  if (mayNeedSudo
                      && _config.TunModeItem.EnableTun
                      && (coreInfo.CoreType is ECoreType.sing_box or ECoreType.mihomo)
                      && Utils.IsNonWindows())' \
          '    private async Task<ProcessService?> RunProcess(CoreInfo? coreInfo, string configPath, bool displayLog, bool mayNeedSudo)
          {
              var useTunWrapper = mayNeedSudo
                  && _config.TunModeItem.EnableTun
                  && coreInfo?.CoreType == ECoreType.sing_box
                  && Utils.IsLinux()
                  && File.Exists("${tunWrapperPath}");

              string fileName;
              if (useTunWrapper)
              {
                  fileName = "${tunWrapperPath}";
              }
              else
              {
                  fileName = CoreInfoManager.Instance.GetCoreExecFile(coreInfo, out var msg);
                  if (fileName.IsNullOrEmpty())
                  {
                      await UpdateFunc(false, msg);
                      return null;
                  }
              }

              try
              {
                  if (mayNeedSudo
                      && !useTunWrapper
                      && _config.TunModeItem.EnableTun
                      && (coreInfo.CoreType is ECoreType.sing_box or ECoreType.mihomo)
                      && Utils.IsNonWindows())'

      substituteInPlace v2rayN/ServiceLib/Services/ProcessService.cs \
        --replace-fail \
          'public class ProcessService : IDisposable
      {
          private readonly Process _process;' \
          'public class ProcessService : IDisposable
      {
          [DllImport("libc", EntryPoint = "kill", SetLastError = true)]
          private static extern int PosixKill(int pid, int sig);

          private readonly Process _process;' \
        --replace-fail \
          '            try
                  {
                      if (Utils.IsNonWindows())
                      {
                          _process.Kill(true);
                      }
                  }
                  catch { }

                  try
                  {
                      _process.Kill();
                  }
                  catch { }' \
          '            if (Utils.IsLinux() && !_process.HasExited)
                  {
                      try
                      {
                          // Allow cores like sing-box to clean up auto_route rules before SIGKILL.
                          if (PosixKill(_process.Id, 15) == 0)
                          {
                              using var cts = new CancellationTokenSource(1500);
                              await _process.WaitForExitAsync(cts.Token);
                          }
                      }
                      catch { }
                  }

                  if (!_process.HasExited)
                  {
                      try
                      {
                          if (Utils.IsNonWindows())
                          {
                              _process.Kill(true);
                          }
                      }
                      catch { }

                      try
                      {
                          _process.Kill();
                      }
                      catch { }
                  }'
    '';
  });
in
{
  environment.systemPackages = [
    v2raynPatched
  ];

  security.wrappers.${tunWrapperName} = {
    owner = "root";
    group = "root";
    capabilities = "cap_net_admin,cap_net_raw+ep";
    source = "${pkgs.unfree.sing-box}/bin/sing-box";
  };
}

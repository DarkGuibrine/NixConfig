{
  flake.modules.nixos.hardware-intel-arc =
    { pkgs, ... }:
    {
      # Intel Arc B570 (Battlemage G21) - Driver xe
      chaotic.mesa-git = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          vpl-gpu-rt
          intel-compute-runtime
          mangohud_git
          gamescope-wsi_git
        ];
        extraPackages32 = with pkgs; [
          pkgsi686Linux.intel-media-driver
          mangohud32_git
          gamescope-wsi32_git
        ];
        fallbackSpecialisation = true;
      };

      ## Versao stable caso nessesaria de acordo com a wiki
      # hardware.graphics = {
      # enable = true;
      #  extraPackages = with pkgs; [
      #    intel-media-driver
      #    vpl-gpu-rt
      #    intel-compute-runtime
      #  ];
      #};

      environment = {
        sessionVariables = {
          LIBVA_DRIVER_NAME = "iHD";
          ANV_SYS_MEM_LIMIT = "50";
        };

        variables = {
          MESA_SHADER_CACHE_MAX_SIZE = "12G";
          GSK_RENDERER = "ngl";
        };

        systemPackages = with pkgs; [
          intel-gpu-tools
          nvtop
          mesa-demos
          vulkan-tools
          libva-utils
          vulkan-utility-libraries
          zink-run
        ];
      };

      services.lact.enable = true;

      # Early KMS (carrega o driver `xe` já no initrd na resolução/144Hz nativa) e desativa DSB para evitar flicker com VRR
      boot = {
        initrd.kernelModules = [ "xe" ];
        kernelParams = [ "xe.enable_dsb=0" ];
      };
    };
}

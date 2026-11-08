{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    let
      zink-run = pkgs.writeShellScriptBin "zink-run" ''
        export MESA_LOADER_DRIVER_OVERRIDE=zink
        export GALLIUM_DRIVER=zink
        export __GLX_VENDOR_LIBRARY_NAME=mesa
        if [ -f /run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json ]; then
          export __EGL_VENDOR_LIBRARY_FILENAMES=/run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json
        fi
        exec "$@"
      '';
    in
    {
      # Intel Arc B570 (Battlemage G21) - Driver xe
      # Fallback caso mesa-git dê problemas:
      # hardware.graphics = {
      #   enable = true;
      #   enable32Bit = true;
      #   extraPackages = with pkgs; [ intel-media-driver vpl-gpu-rt intel-compute-runtime mangohud_git ];
      #   extraPackages32 = with pkgs.pkgsi686Linux; [ intel-media-driver ];
      # };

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
          nvtopPackages.full
          mesa-demos
          vulkan-tools
          libva-utils
          vulkan-utility-libraries
          zink-run
        ];
      };

      # LACT - Monitoramento, telemetria, curvas de fan e power limits para GPU (suporte ao driver xe)
      services.lact.enable = true;

      # Desativa Display State Buffer para evitar flicker com VRR no driver xe
      boot.kernelParams = [ "xe.enable_dsb=0" ];
    };
}

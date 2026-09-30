{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      # Arc B570 = Battlemage G21 (8086:e20c), driver `xe`.
      hardware.graphics = {
        enable = true;
        enable32Bit = true;
        extraPackages = with pkgs; [
          intel-media-driver
          vpl-gpu-rt
          intel-compute-runtime
          # Camada Vulkan do MangoHud. Registra VK_LAYER_MANGOHUD
          # globalmente para que o gamescope (via --mangoapp) e o Steam
          # encontrem o overlay. Só é ativado quando o app pede.
          mangohud
        ];
        # Sem isto o VAAPI não existe em binários 32-bit (Wine/Proton).
        # vpl-gpu-rt fica de fora: `meta.platforms` dele é só x86_64-linux.
        extraPackages32 = with pkgs.pkgsi686Linux; [
          intel-media-driver
        ];
      };

      environment.sessionVariables = {
        LIBVA_DRIVER_NAME = "iHD";
        ANV_SYS_MEM_LIMIT = "50";
      };

      environment.systemPackages = with pkgs; [
        intel-gpu-tools
        nvtopPackages.full
        mesa-demos
      ];
      boot.kernelParams = [ "xe.enable_dsb=0" ];
    };
}

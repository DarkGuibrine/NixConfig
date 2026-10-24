{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      # Intel Arc B570 (Battlemage G21) - Driver xe
      hardware.graphics = {
        enable = true;
        enable32Bit = true;
        extraPackages = with pkgs; [
          intel-media-driver
          vpl-gpu-rt
          intel-compute-runtime
          mangohud_git
        ];
        extraPackages32 = with pkgs.pkgsi686Linux; [
          intel-media-driver
        ];
      };


      #chaotic.mesa-git = { # Subistituir por ```hardware.graphics``` caso o git de problemas
      #  enable = true;
        #enable32Bit = true;
        #package = pkgs.mesa;
        #package32 = pkgs.pkgsi686Linux.mesa;
      #  extraPackages = with pkgs; [
      #    intel-media-driver
      #    vpl-gpu-rt
      #    intel-compute-runtime
      #    mangohud
      #  ];
      #  extraPackages32 = with pkgs.pkgsi686Linux; [
      #    intel-media-driver
      #  fallbackSpecialisation = false;
      #};

      # Variáveis de ambiente gráficas
      environment.sessionVariables = {
        LIBVA_DRIVER_NAME = "iHD";
        ANV_SYS_MEM_LIMIT = "50";
      };

      environment.systemPackages = with pkgs; [
        intel-gpu-tools
        nvtopPackages.full
        mesa-demos
        vulkan-tools
      ];

      # Kernel Parameters
      boot.kernelParams = [ "xe.enable_dsb=0" ];
    };

}

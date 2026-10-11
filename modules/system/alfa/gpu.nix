{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      # Intel Arc B570 (Battlemage G21) - Driver xe
      chaotic.mesa-git = {
        enable = true;
        package = pkgs.mesa-git;
        package32 = pkgs.pkgsi686Linux.mesa-git;
        extraPackages = with pkgs; [
          intel-media-driver-git
          vpl-gpu-rt
          intel-compute-runtime
          mangohud-git
        ];
        extraPackages32 = with pkgs.pkgsi686Linux; [
          intel-media-driver-git
        ];
      };

      ## Mesa Stable
      #       hardware.graphics = {
      #  enable = true;
      #  enable32Bit = true;
      #  package = pkgs.mesa;
      #  package32 = pkgs.pkgsi686Linux.mesa;
      #  extraPackages = with pkgs; [
      #    intel-media-driver
      #    vpl-gpu-rt
      #    intel-compute-runtime
      #    mangohud
      #  ];
      #  extraPackages32 = with pkgs.pkgsi686Linux; [
      #    intel-media-driver-git
      #  ];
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
        mesa-git
        vulkan-tools-git
      ];

      # Kernel Parameters
      boot.kernelParams = [ "xe.enable_dsb=0" ];
    };
}

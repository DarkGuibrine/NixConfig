{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      chaotic.mesa-git = {
        enable = true;
        extraPackages = with pkgs; [
          intel-compute-runtime
          intel-media-driver
          vpl-gpu-rt
        ];
        fallbackSpecialisation = false;
      };

      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };

      environment.sessionVariables = {
        LIBVA_DRIVER_NAME = "iHD";
      };

      environment.systemPackages = with pkgs; [
        intel-gpu-tools
      ];

      boot.kernelParams = [
        "xe.enable_dsb=0"
        "xe.enable_fbc=0"
      ];
    };
}

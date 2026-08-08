{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  services.xserver.videoDrivers = [ "modesetting" ];

  chaotic.mesa-git = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
      intel-compute-runtime
    ];
    extraPackages32 = with pkgs; [
      intel-media-driver
    ];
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

  hardware.enableRedistributableFirmware = true;
  boot.kernelParams = [
    "xe.enable_dsb=0"
    "xe.enable_fbc=0"
  ];

}

{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  chaotic.mesa-git = {
    enable = true;
    extraPackages = with pkgs; [
      intel-compute-runtime
      intel-media-driver
      vpl-gpu-rt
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

  boot.kernelParams = [
    "xe.enable_dsb=0"
    "xe.enable_fbc=0"
    "pcie_aspm=off"
    "pcie_port_pm=off"
    "nvme_core.default_ps_max_latency_us=0"
    "pci=nomsi"
  ];

}

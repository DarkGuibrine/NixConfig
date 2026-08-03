{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  ## Driver da nvidia proprietario

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true; # Obrigatório para jogos 32-bit (Steam/Wine)
    };
    nvidia = {
      open = false;
      modesetting.enable = true;
      powerManagement.enable = true;
      nvidiaSettings = true;
    };
    nvidia.package = pkgs.linuxPackages_cachyos.nvidiaPackages.legacy_580;
  };

  ## Teste sobre o nvk nao recomendo usar

  #services.xserver.videoDrivers = [ "nouveau" ];
  #hardware.graphics = {
  # enable = true;
  # extraPackages = with pkgs; [
  #   mesa
  # ];
  #};

  #hardware.enableRedistributableFirmware = true;
  #environment.variables = {
  #  MESA_VK_DRIVER_OVERRIDE = "nvk";
  #  VK_ICD_FILENAMES = "/run/opengl-driver/share/vulkan/icd.d/nouveau_icd.x86_64.json";
  #};
}

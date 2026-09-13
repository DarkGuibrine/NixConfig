{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  ## Virtualização QEMU/KVM + virt-manager
  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        runAsRoot = true;
        swtpm.enable = true;
      };
      onShutdown = "shutdown";
    };
    spiceUSBRedirection.enable = true;
  };

  programs.virt-manager.enable = true;

  services.spice-vdagentd.enable = true;

  environment.systemPackages = with pkgs; [
    ## virt-install já vem incluso no pacote virt-manager
    virt-viewer
    spice-gtk
    swtpm
  ];
}

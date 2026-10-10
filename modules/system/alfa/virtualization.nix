{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      # Libvirt / QEMU-KVM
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

      # Virt-Manager (GUI)
      programs.virt-manager.enable = true;

      # Pacotes auxiliares
      environment.systemPackages = with pkgs; [
        virt-viewer
        spice-gtk
        swtpm
      ];
    };
}

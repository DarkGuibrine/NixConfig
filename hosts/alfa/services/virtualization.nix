{
  flake.modules.nixos.alfa =
    { pkgs, ... }:
    {
      virtualisation = {
        waydroid.enable = true;
        libvirtd = {
          enable = true;
          qemu = {
            package = pkgs.qemu_kvm;
            # Executa VMs como usuário isolado `qemu-libvirtd` em vez de root
            runAsRoot = false;
            swtpm.enable = true;
          };
          onShutdown = "shutdown";
        };
        spiceUSBRedirection.enable = true;
      };

      # Libera apenas DNS (53) e DHCP (67) na bridge do Waydroid, isolando daemons do host contra APKs Android
      networking.firewall.interfaces.waydroid0 = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [
          53
          67
        ];
      };

      programs.virt-manager.enable = true;

      environment.systemPackages = with pkgs; [
        virt-viewer
        spice-gtk
        swtpm
        wine64Packages.staging
        winetricks
        winboat
      ];
    };
}

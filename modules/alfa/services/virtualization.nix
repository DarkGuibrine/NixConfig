{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      virtualisation = {
        waydroid.enable = true;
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

      # Permite DHCP/DNS e tráfego da bridge do Waydroid no firewall nftables
      networking.firewall.trustedInterfaces = [ "waydroid0" ];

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

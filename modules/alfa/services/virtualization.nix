{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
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

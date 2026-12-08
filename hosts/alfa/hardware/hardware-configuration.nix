{
  flake.modules.nixos.alfa = {
    boot.initrd = {
      availableKernelModules = [
        "zfs"
        "usb_storage"
        "usbhid"
        "sd_mod"
      ];
      kernelModules = [ "zfs" ];
    };

    fileSystems = {
      "/" = {
        device = "zpool/root";
        fsType = "zfs";
        options = [ "zfsutil" ];
      };

      "/nix" = {
        device = "zpool/nix";
        fsType = "zfs";
        options = [ "zfsutil" ];
      };

      "/var" = {
        device = "zpool/var";
        fsType = "zfs";
        options = [ "zfsutil" ];
      };

      "/home" = {
        device = "zpool/home";
        fsType = "zfs";
        options = [ "zfsutil" ];
      };

      "/boot" = {
        device = "/dev/disk/by-uuid/6029-A44C";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };
    };

    swapDevices = [ ];
  };
}

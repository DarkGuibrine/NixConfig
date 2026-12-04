{
  nixos.alfa =
    { pkgs, ... }:
    {
      hardware.i2c.enable = true;
      users.groups.i2c = { };

      # Ativar o wake on lan
      networking.interfaces.enp12s0.wakeOnLan.enable = true;

      environment.systemPackages = with pkgs; [
        dmidecode
        ethtool
        i2c-tools
        pciutils
        usbutils
      ];

      services = {
        # Serviço de update de firmwares
        fwupd.enable = true;

        # sistema de controle de rgb
        hardware.openrgb = {
          enable = true;
          motherboard = "amd";
          package = pkgs.openrgb-with-all-plugins;
        };

        udev = {
          enable = true;
          extraRules = ''
            # Attack Shark — um symlink por device, senão o segundo HIDRAW falha
            KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa60", SYMLINK+="xenta-mouse", TAG+="uaccess"
            KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa55", SYMLINK+="xenta-mouse-aux", TAG+="uaccess"

            # Akko Keyboard (WebHID)
            KERNEL=="hidraw*", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", TAG+="uaccess"
            SUBSYSTEM=="usb", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", TAG+="uaccess"
          '';
        };
      };
    };
}

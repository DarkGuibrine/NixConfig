{
  flake.modules.nixos.alfa =
    { pkgs, ... }:
    {
      hardware.i2c.enable = true;
      users.groups.i2c = { };

      networking.interfaces.enp12s0.wakeOnLan.enable = true;

      # Fone Bluetooth: sempre em A2DP (sem fallback para HSP/HFP).
      services.pipewire.wireplumber.extraConfig."51-echo-pop-fix"."monitor.bluez.rules" = [
        {
          matches = [ { "device.name" = "bluez_card.28_73_F6_BF_EA_34"; } ];
          actions.update-props = {
            "bluez5.auto-connect" = [ "a2dp_sink" ];
            "device.profile" = "a2dp-sink";
          };
        }
      ];

      environment.systemPackages = with pkgs; [
        dmidecode
        ethtool
        i2c-tools
        pciutils
        usbutils
      ];

      services = {
        fwupd.enable = true;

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

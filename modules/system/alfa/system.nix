{ ... }:
{
  hosts.Alfa.nixos = {
    # NetworkManager & Firewall
    networking = {
      networkmanager.enable = true;
      interfaces.enp12s0.wakeOnLan.enable = true;
      firewall.interfaces.wt0.allowedTCPPorts = [ 22 ];
      firewall.allowedUDPPorts = [ ];
    };

    # Bluetooth
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Enable = "Source,Sink,Media,Socket";
          Experimental = true;
        };
      };
    };

    # PipeWire / Áudio
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.extraConfig."51-echo-pop-fix" = {
        "monitor.bluez.properties" = {
          "bluez5.codecs" = [
            "sbc"
            "sbc_xq"
            "aac"
            "aptx"
            "aptx_hd"
          ];
          "bluez5.roles" = [
            "a2dp_source"
            "hsp_hs"
            "hfp_hf"
          ];
        };
        "monitor.bluez.rules" = [
          {
            matches = [ { "device.name" = "bluez_card.28_73_F6_BF_EA_34"; } ];
            actions = {
              update-props = {
                "bluez5.auto-connect" = [ "a2dp_sink" ];
                "device.profile" = "a2dp-sink";
              };
            };
          }
        ];
      };
    };

    # Real-time Kit (áudio baixa latência)
    security.rtkit.enable = true;

    # Locale Settings (PT-BR)
    i18n = {
      extraLocaleSettings = {
        LC_ADDRESS = "pt_BR.UTF-8";
        LC_IDENTIFICATION = "pt_BR.UTF-8";
        LC_MEASUREMENT = "pt_BR.UTF-8";
        LC_MONETARY = "pt_BR.UTF-8";
        LC_NAME = "pt_BR.UTF-8";
        LC_NUMERIC = "pt_BR.UTF-8";
        LC_PAPER = "pt_BR.UTF-8";
        LC_TELEPHONE = "pt_BR.UTF-8";
        LC_TIME = "pt_BR.UTF-8";
      };
    };

    # Keyboard Layout
    services.xserver.xkb = {
      layout = "us";
      variant = "intl";
    };
    console.keyMap = "us";

    # Fish Aliases (host-specific)
    programs.fish.shellAliases = {
      gitupdate = "git add -A && git commit -m";
    };
  };
}

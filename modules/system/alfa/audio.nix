{ ... }:
{
  hosts.Alfa.nixos = {
    # PipeWire / Áudio de Baixa Latência
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      extraConfig.pipewire."92-low-latency" = {
        "context.properties" = {
          "default.clock.rate" = 48000;
          "default.clock.allowed-rates" = [
            44100
            48000
            88200
            96000
            192000
          ];
          "default.clock.quantum" = 512;
          "default.clock.min-quantum" = 32;
          "default.clock.max-quantum" = 1024;
        };
      };
      extraConfig.pipewire-pulse."92-low-latency" = {
        "context.properties" = {
          "pulse.min.req" = "32/48000";
          "pulse.default.req" = "512/48000";
          "pulse.max.req" = "1024/48000";
          "pulse.min.quantum" = "32/48000";
          "pulse.max.quantum" = "1024/48000";
        };
      };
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

    # Real-time Kit (áudio baixa latência)
    security.rtkit.enable = true;
  };
}

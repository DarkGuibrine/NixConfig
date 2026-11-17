{
  hosts.Alfa.nixos = {
    # Codec HDA: desativa powersave para eliminar estalos/cliques e latência
    boot.extraModprobeConfig = ''
      options snd_hda_intel power_save=0 power_save_controller=N
    '';

    services = {
      # PipeWire / Áudio de Baixa Latência
      pipewire = {
        enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
        pulse.enable = true;
        extraConfig = {
          pipewire."92-low-latency" = {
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
          pipewire-pulse."92-low-latency" = {
            "context.properties" = {
              "pulse.min.req" = "128/48000";
              "pulse.default.req" = "512/48000";
              "pulse.max.req" = "1024/48000";
              "pulse.min.quantum" = "128/48000";
              "pulse.max.quantum" = "1024/48000";
            };
          };
        };
        wireplumber.extraConfig."51-echo-pop-fix" = {
          "wireplumber.settings" = {
            # Evita queda automática de A2DP estéreo (48kHz) para HSP/HFP mono (8/16kHz) em jogos/Discord
            "bluetooth.autoswitch-to-headset-profile" = false;
          };
          "monitor.bluez.properties" = {
            "bluez5.codecs" = [
              "sbc"
              "sbc_xq"
              "aac"
              "aptx"
              "aptx_hd"
              "ldac"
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
              actions.update-props = {
                "bluez5.auto-connect" = [ "a2dp_sink" ];
                "device.profile" = "a2dp-sink";
              };
            }
          ];
        };
      };

      # Acesso de baixa latência a timers de hardware e DMA para @audio
      udev.extraRules = ''
        KERNEL=="rtc0", GROUP="audio"
        KERNEL=="hpet", GROUP="audio"
        DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"
      '';
    };

    # Bluetooth
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings.General = {
        Enable = "Source,Sink,Media,Socket";
        Experimental = true;
      };
    };

    # Real-time Kit & limites PAM (@audio)
    security = {
      rtkit.enable = true;
      pam.loginLimits = [
        {
          domain = "@audio";
          item = "rtprio";
          type = "-";
          value = "99";
        }
        {
          domain = "@audio";
          item = "nice";
          type = "-";
          value = "-11";
        }
        {
          domain = "@audio";
          item = "memlock";
          type = "-";
          value = "unlimited";
        }
      ];
    };

    systemd.services.rtkit-daemon.serviceConfig.LogLevelMax = "info";
  };
}

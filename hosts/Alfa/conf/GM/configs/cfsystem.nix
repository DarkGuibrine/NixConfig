{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  networking = {
    networkmanager.enable = true;
    interfaces.enp9s0.wakeOnLan.enable = true;
    firewall.allowedTCPPorts = [ 22 ];
    firewall.allowedUDPPorts = [ ];
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    wireplumber.extraConfig."51-echo-pop-fix" = {
      "monitor.bluez.rules" = [
        {
          matches = [ { "device.name" = "bluez_card.28:73:F6:BF:EA:34"; } ];
          actions = {
            update-props = {
              "bluez5.profile" = "a2dp_sink";
              "bluez5.auto-connect" = [ "a2dp_sink" ];
            };
          };
        }
      ];
    };
  };

  security.rtkit.enable = true;

  systemd.user.services.echo-a2dp-fix = {
    description = "Força Echo Pop a usar perfil A2DP Sink";
    after = [ "pipewire-session-manager.service" ];
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];

    serviceConfig = {
      Type = "simple";
      Restart = "on-failure";
      RestartSec = 5;
    };

    script = let
      inherit (pkgs) pipewire dbus jq gnugrep;
    in ''
      MAC_UNDER="28_73_F6_BF_EA_34"

      fix_echo() {
        ${dbus}/bin/dbus-send --print-reply --system \
          --dest=org.bluez \
          /org/bluez/hci0/dev_$MAC_UNDER \
          org.bluez.Device1.ConnectProfile \
          string:0000110b-0000-1000-8000-00805f9b34fb >/dev/null 2>&1

        sleep 2

        DEV_ID=$(${pipewire}/bin/pw-dump 2>/dev/null | ${jq}/bin/jq -r "
          .[] | select(.info.props.\"device.name\" == \"bluez_card.$MAC_UNDER\") | .id" 2>/dev/null)

        if [ -n "$DEV_ID" ] && [ "$DEV_ID" != "null" ]; then
          SINK_IDX=$(${pipewire}/bin/pw-dump 2>/dev/null | ${jq}/bin/jq -r "
            .[] | select(.info.props.\"device.name\" == \"bluez_card.$MAC_UNDER\") |
            .info.params.EnumProfile[] | select(.name == \"a2dp-sink\") | .index" 2>/dev/null)

          if [ -n "$SINK_IDX" ] && [ "$SINK_IDX" != "null" ]; then
            ${pipewire}/bin/pw-cli set-param "$DEV_ID" Profile "{ \"index\": $SINK_IDX, \"name\": \"a2dp-sink\" }" >/dev/null 2>&1
          fi
        fi
      }

      fix_echo

      ${pipewire}/bin/pw-mon 2>/dev/null | while IFS= read -r line; do
        if echo "$line" | ${gnugrep}/bin/grep -q "bluez_card.$MAC_UNDER"; then
          sleep 3
          fix_echo
        fi
      done
    '';
  };

  time.timeZone = "America/Bahia";

  i18n = {
    defaultLocale = "pt_BR.UTF-8";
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

  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };
  console.keyMap = "us";

  programs.fish.shellAliases = {
    upd = "nh home switch -a -u && nh os switch -a";
    gitupdate = "git add . && git commit && git push origin main";
  };

  programs.fish.enable = true;
  programs.bash = {
    interactiveShellInit = ''
      if [[ $(${pkgs.procps}/bin/ps --no-header --pid=$PPID --format=comm) != "fish" && -z ''${BASH_EXECUTION_STRING} ]]
         then
           shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
           exec ${pkgs.fish}/bin/fish $LOGIN_OPTION
         fi '';
  };
}

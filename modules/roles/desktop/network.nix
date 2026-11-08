{
  roles.desktop = {
    nixos =
      { pkgs, ... }:
      {
        networking = {
          networkmanager.enable = true;
          firewall.trustedInterfaces = [ "wt0" ];
        };

        services.netbird.ui.enable = true;

        boot.kernel.sysctl."net.ipv6.conf.all.forwarding" = true;

        i18n.extraLocaleSettings = {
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

        services.xserver.xkb = {
          layout = "us";
          variant = "altgr-intl";
        };
        console.keyMap = "us";

        environment.systemPackages = with pkgs; [
          freerdp
          sshfs
        ];
      };

    home =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.proton-vpn ];
      };
  };
}

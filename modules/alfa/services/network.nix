{
  hosts.Alfa = {
    nixos =
      { pkgs, ... }:
      {
        networking = {
          networkmanager.enable = true;
          firewall.trustedInterfaces = [ "wt0" ];
        };

        boot.kernel.sysctl."net.ipv6.conf.all.forwarding" = true;

        i18n.extraLocaleSettings = {
          LC_MESSAGES = "en_US.UTF-8";
          LANGUAGE = "en_US:en";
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
          variant = "intl";
        };
        console.keyMap = "us";

        environment.systemPackages = with pkgs; [
          dig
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

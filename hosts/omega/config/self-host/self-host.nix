{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

{

  # NetBird é o overlay principal (bloco 100.104.0.0/16). Tailscale removido.

  services.netbird = {
    enable = true;
    ui.enable = true;
  };

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
      PermitEmptyPasswords = false;
      KbdInteractiveAuthentication = false;
      X11Forwarding = false;
      MaxAuthTries = 3;
    };
  };

  services.fail2ban.enable = true;

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = true;
    "net.ipv4.conf.all.forwarding" = true;
    "net.ipv6.conf.all.forwarding" = true;
    "net.ipv6.conf.default.forwarding" = true;
  };

  users.groups.docker = { };
  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
    daemon.settings = {
      ipv6 = true;
      fixed-cidr-v6 = "fd00:db8:1::/64";
      ip6tables = true;
    };
  };

}

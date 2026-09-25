{ ... }:
{
  hosts.omega.nixos = {
    boot.kernel.sysctl = {
      "net.ipv4.ip_forward" = true;
      "net.ipv4.conf.all.forwarding" = true;
      "net.ipv6.conf.all.forwarding" = true;
      "net.ipv6.conf.default.forwarding" = true;
    };

    users.groups.docker = { };
    virtualisation.docker = {
      daemon.settings = {
        ipv6 = true;
        fixed-cidr-v6 = "fd00:db8:1::/64";
        ip6tables = true;
      };
    };
  };
}

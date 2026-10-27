{ ... }:
{
  hosts.omega.nixos = {
    boot = {
      kernelModules = [ "tcp_bbr" ];
      kernel.sysctl = {
        "net.ipv4.ip_forward" = true;
        "net.ipv4.conf.all.forwarding" = true;
        "net.ipv6.conf.all.forwarding" = true;
        "net.ipv6.conf.default.forwarding" = true;

        # Otimizações de rede & ZRAM para VPS
        "net.core.default_qdisc" = "fq";
        "net.ipv4.tcp_congestion_control" = "bbr";
        "vm.swappiness" = 100;
      };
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

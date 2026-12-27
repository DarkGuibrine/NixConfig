{
  flake.modules.nixos.omega = {
    boot = {
      kernelModules = [ "tcp_bbr" ];
      kernel.sysctl = {
        # IPv4 forwarding já é definido por `services.netbird.useRoutingFeatures = "server"`.
        "net.ipv6.conf.all.forwarding" = true;
        "net.ipv6.conf.default.forwarding" = true;

        # O forwarding faz o kernel zerar accept_ra nas interfaces. No uplink do
        # Oracle isso descartaria os Router Advertisements e o IPv6 global/rota
        # default expiraria; 2 mantém o SLAAC mesmo com forwarding ligado.
        "net.ipv6.conf.enp0s6.accept_ra" = 2;
        "net.ipv6.conf.enp0s6.accept_ra_defrtr" = 1;

        "net.core.default_qdisc" = "fq";
        # net.core.* é global (não por netns): elevar aqui permite que o
        # Technitium use buffers UDP de 4096 KB dentro do container.
        "net.core.rmem_max" = 8388608;
        "net.core.wmem_max" = 8388608;
        "net.ipv4.tcp_congestion_control" = "bbr";
        "net.ipv4.tcp_mtu_probing" = 1;
        "net.ipv4.ip_nonlocal_bind" = 1;
        "vm.swappiness" = 100;
      };
    };
  };
}

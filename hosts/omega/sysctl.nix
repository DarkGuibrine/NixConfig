{
  hosts.omega.nixos = {
    boot = {
      kernelModules = [ "tcp_bbr" ];
      kernel.sysctl = {
        "net.ipv4.ip_forward" = true;
        "net.ipv4.conf.all.forwarding" = true;
        "net.ipv6.conf.all.forwarding" = true;
        "net.ipv6.conf.default.forwarding" = true;

        # O forwarding faz o kernel zerar accept_ra nas interfaces. No uplink do
        # Oracle isso descartaria os Router Advertisements e o IPv6 global/rota
        # default expiraria; 2 mantém o SLAAC mesmo com forwarding ligado.
        "net.ipv6.conf.enp0s6.accept_ra" = 2;
        "net.ipv6.conf.enp0s6.accept_ra_defrtr" = 1;

        # Otimizações de rede, bind antecipado na wt0 & ZRAM para VPS
        "net.core.default_qdisc" = "fq";
        # net.core.* é global (não por netns): elevar aqui permite que o
        # Technitium use buffers UDP de 4096 KB dentro do container.
        "net.core.rmem_max" = 8388608;
        "net.core.wmem_max" = 8388608;
        "net.ipv4.tcp_congestion_control" = "bbr";
        "net.ipv4.tcp_mtu_probing" = 1;
        "net.ipv4.ip_nonlocal_bind" = 1;
        "vm.swappiness" = 100;

        # Hardening de rede & kernel para VPS exposta
        "net.ipv4.tcp_syncookies" = 1;
        "net.ipv4.tcp_rfc1337" = 1;
        "net.ipv4.conf.all.accept_redirects" = 0;
        "net.ipv4.conf.default.accept_redirects" = 0;
        "net.ipv6.conf.all.accept_redirects" = 0;
        "net.ipv6.conf.default.accept_redirects" = 0;
        "net.ipv4.conf.all.send_redirects" = 0;
        "net.ipv4.conf.default.send_redirects" = 0;
        "net.ipv4.conf.all.accept_source_route" = 0;
        "net.ipv6.conf.all.accept_source_route" = 0;
        "net.ipv4.icmp_ignore_bogus_error_responses" = 1;
        "kernel.kptr_restrict" = 2;
        "kernel.dmesg_restrict" = 1;
        "kernel.yama.ptrace_scope" = 1;
        "fs.suid_dumpable" = 0;
      };
    };
  };
}

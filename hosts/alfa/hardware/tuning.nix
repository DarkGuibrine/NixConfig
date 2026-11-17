{
  hosts.Alfa.nixos =
    {
      lib,
      pkgs,
      ...
    }:
    {
      environment = {
        variables = {
          NH_SHOW_ACTIVATION_LOGS = "1";
          PROTON_ENABLE_NTSYNC = "1";
          WINE_NT_SYNC = "1";
        };

        # Utilitários empacotados em `pkgs/` (injetados via `overlays/default.nix`)
        systemPackages = with pkgs; [
          topmem
          kerver
          game-performance
        ];
      };

      security.pam.loginLimits = [
        {
          domain = "*";
          item = "nofile";
          type = "-";
          value = "1048576";
        }
      ];

      # --- Kernel, Módulos & Sysctl ---
      boot = {
        modprobeConfig.enable = true;
        kernelModules = [
          "tcp_bbr"
          "ntsync" # Sincronização NT para Proton / Wine
        ];
        blacklistedKernelModules = [
          "iTCO_wdt" # Desativa watchdog Intel TCO (libera hardware PMU)
          "sp5100_tco" # Desativa watchdog AMD SP5100 (libera hardware PMU)
        ];
        kernelParams = [
          "amd_pstate=active" # CPPC autônomo para CPUs AMD Ryzen (menor latência de clock)
          "zswap.enabled=0" # Garante que o zswap não interfira com o ZRAM
          "nowatchdog" # Desliga watchdogs no boot
        ];
        kernel.sysctl = {
          # CPU, Agendamento & Hardening seguro para Desktop/Gaming
          "kernel.split_lock_mitigate" = 0; # Previne penalidade a split locks em jogos e Wine
          "kernel.unprivileged_userns_clone" = 1; # Sandboxes modernas (Steam, Flatpak, Chromium)
          "kernel.nmi_watchdog" = 0; # Sem interrupções periódicas de NMI
          "kernel.printk" = "3 3 3 3"; # Reduz spam de log no console
          "kernel.kptr_restrict" = 2;
          "kernel.dmesg_restrict" = 1;
          "kernel.yama.ptrace_scope" = 1;
          "fs.suid_dumpable" = 0;

          # Memória & ZRAM (32GB RAM + ZRAM 40% + ZFS ARC limitado a 12 GiB)
          "vm.swappiness" = 150; # Prioriza comprimir páginas frias anônimas no ZRAM
          "vm.vfs_cache_pressure" = 50; # Retém cache VFS (inodes/dentries) na RAM
          "vm.dirty_bytes" = 268435456; # Limite de 256MB para dados dirty (elimina write stutters)
          "vm.dirty_background_bytes" = 67108864; # 64MB inicia flusher em background
          "vm.dirty_writeback_centisecs" = 1500; # 15s intervalo de wakeup dos flushers
          "vm.page-cluster" = 0; # Sem swap readahead (ideal para páginas individuais no ZRAM)
          "vm.min_free_kbytes" = 262144; # 256MB de reserva contra memory starvation súbito
          "vm.watermark_boost_factor" = 0; # Elimina picos do kswapd durante alocações rápidas de jogos
          "vm.watermark_scale_factor" = 125; # Suaviza liberação de memória
          "vm.compaction_proactiveness" = 0; # Desativa compactação proativa que gera micro-stutters
          "vm.max_map_count" = 2147483642; # Previne crash por limite de mmap em jogos pesados (UE5)
          "vm.zone_reclaim_mode" = 0;

          # Rede, BBR TCP & Hardening contra spoofing local
          "net.core.default_qdisc" = "fq";
          "net.ipv4.tcp_congestion_control" = "bbr";
          "net.core.netdev_max_backlog" = 16384;
          "net.core.somaxconn" = 8192;
          "net.core.rmem_max" = 16777216;
          "net.core.wmem_max" = 16777216;
          "net.core.optmem_max" = 65536;
          "net.ipv4.tcp_rmem" = "4096 87380 16777216";
          "net.ipv4.tcp_wmem" = "4096 65536 16777216";
          "net.ipv4.tcp_fastopen" = 3;
          "net.ipv4.tcp_slow_start_after_idle" = 0;
          "net.ipv4.tcp_mtu_probing" = 1;
          "net.ipv4.tcp_rfc1337" = 1;
          "net.ipv4.ip_nonlocal_bind" = 1; # Permite bind nos IPs da wt0 antes do handshake NetBird concluir
          "net.ipv4.conf.all.accept_redirects" = 0;
          "net.ipv4.conf.default.accept_redirects" = 0;
          "net.ipv6.conf.all.accept_redirects" = 0;
          "net.ipv6.conf.default.accept_redirects" = 0;
          "net.ipv4.conf.all.send_redirects" = 0;
          "net.ipv4.conf.default.send_redirects" = 0;

          # Limites de Descritores de Arquivos
          "fs.file-max" = 2097152;
          "fs.inotify.max_user_watches" = 524288;
          "fs.inotify.max_user_instances" = 1024;
        };
      };

      # --- Systemd Otimizações & Tmpfiles ---
      systemd = {
        settings.Manager = {
          DefaultTimeoutStartSec = "15s";
          DefaultTimeoutStopSec = "10s";
          DefaultLimitNOFILE = "2048:2097152";
        };

        user.settings.Manager = {
          DefaultTimeoutStartSec = "15s";
          DefaultTimeoutStopSec = "10s";
          DefaultLimitNOFILE = "1024:1048576";
        };

        services."user@".serviceConfig.Delegate = [
          "cpu"
          "cpuset"
          "io"
          "memory"
          "pids"
        ];

        tmpfiles.rules = [
          # Otimização tcmalloc / THP
          "w! /sys/kernel/mm/transparent_hugepage/defrag - - - - defer+madvise"

          # THP Shrinker (Kernel 6.12+): split THP quando >80% (409/512) zero-filled
          "w! /sys/kernel/mm/transparent_hugepage/khugepaged/max_ptes_none - - - - 409"

          # Limpeza de coredump para 3 dias
          "e /var/lib/systemd/coredump - - - 3d"
        ];
      };

      # --- I/O Schedulers & Scheduler BPF (sched-ext) ---
      services = {
        udev.extraRules = ''
          # NVMe SSD: Scheduler 'none' (menor latência e sem overhead de fila para NVMe multi-queue)
          ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/rotational}=="0", \
              ATTR{queue/scheduler}="none"

          # SATA / Discos externos
          ACTION=="add|change", KERNEL=="sd[a-z]*", ATTR{queue/rotational}=="1", \
              ATTR{queue/scheduler}="bfq"
          ACTION=="add|change", KERNEL=="sd[a-z]*", ATTR{queue/rotational}=="0", \
              ATTR{queue/scheduler}="mq-deadline"
          ACTION=="add|change", KERNEL=="mmcblk[0-9]*", ATTR{queue/rotational}=="0", \
              ATTR{queue/scheduler}="mq-deadline"

          # SATA ALPM em max_performance
          ACTION=="add", SUBSYSTEM=="scsi_host", KERNEL=="host*", \
              ATTR{link_power_management_supported}=="1", \
              ATTR{link_power_management_policy}=="*", \
              ATTR{link_power_management_policy}="max_performance"

          # Desativa spin-down APM em discos rígidos ATA
          ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", \
              ENV{ID_BUS}=="ata", RUN+="${pkgs.hdparm}/bin/hdparm -B 254 -S 0 /dev/%k"
        '';

        # Necessário para o utilitário `game-performance` (independente da DE ativa)
        power-profiles-daemon.enable = lib.mkDefault true;

        scx-loader = {
          enable = true;
          schedsPackages = [ pkgs.scx.rustscheds ];
          config = {
            default_sched = "scx_lavd";
            default_mode = "Auto";
          };
        };

        # Desativado deliberadamente: o ananicy-cpp altera nice/classes de agendamento
        # conflitando com a heurística de virtual deadlines do scx_lavd.
        ananicy.enable = false;
      };
    };
}

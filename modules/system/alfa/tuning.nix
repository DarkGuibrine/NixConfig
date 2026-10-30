{ ... }:
{
  hosts.Alfa.nixos =
    {
      lib,
      pkgs,
      ...
    }:
    let
      # --- Ferramentas Úteis de Diagnóstico e Performance ---
      topmem =
        let
          luaEnv = pkgs.lua.withPackages (ps: [ ps.luv ]);
        in
        pkgs.runCommand "topmem"
          {
            nativeBuildInputs = [ pkgs.makeWrapper ];
            meta.description = "Monitor rápido de memória, swap e KSM por processo";
          }
          ''
            mkdir -p $out/bin
            cp ${
              pkgs.fetchurl {
                url = "https://raw.githubusercontent.com/CachyOS/CachyOS-settings/4bcb3e3bf8a0c6763dbd935d14430c60d7ff5a37/usr/bin/topmem";
                hash = "sha256-kcFZs1+JJ1hGaV9seczFWcM/gXABL/psMLa1nzdID/Y=";
              }
            } $out/bin/topmem
            chmod +x $out/bin/topmem
            PATH="${luaEnv}/bin:$PATH" patchShebangs $out/bin/topmem
          '';

      kerver = pkgs.writeShellScriptBin "kerver" ''
        PATH="${
          lib.makeBinPath (
            with pkgs;
            [
              systemd
              gnugrep
              gnused
              procps
              findutils
              coreutils
              gzip
            ]
          )
        }:$PATH"

        function fetch_scheds {
            echo "$(journalctl --output cat -k | grep -i scheduler | grep -Pv '^(?=.*sched_ext: BPF scheduler)(?=.*enabled)')"

            ENABLED_SCHEDULER_LINE=$(journalctl --output cat -k | grep -i "sched_ext: BPF scheduler" | tail -n1 | grep "enabled")

            if [ -z "$ENABLED_SCHEDULER_LINE" ]; then
                exit 0
            fi

            SCHEDULER_NAME=$(echo "$ENABLED_SCHEDULER_LINE" | sed -n 's/.*BPF scheduler "\([^"]*\)".*/\1/p')

            if [ -z "$SCHEDULER_NAME" ]; then
                echo "Could not parse scheduler name from: $ENABLED_SCHEDULER_LINE"
                exit 1
            fi

            PROCESS_HINT=$(echo "$SCHEDULER_NAME" | cut -d'_' -f1)
            PROCESS_CMD_LINE=$(pgrep -fo "$PROCESS_HINT" | xargs -r ps -o cmd --pid | tr -d '\n')

            OPTIONS=""
            if [ -n "$PROCESS_CMD_LINE" ]; then
                OPTIONS=$(echo -n "$PROCESS_CMD_LINE" | sed -E "s/^[^[:space:]]+//; s/^[[:space:]]+//")
                if [ -n "$OPTIONS" ]; then
                    OPTIONS="with options $OPTIONS"
                fi
            fi

            echo "$ENABLED_SCHEDULER_LINE $OPTIONS"
        }

        cat << EOF
        Check kernel version:

        $(cat /proc/version 2>/dev/null && uname -a)


        Check x86_64 support:

        $(${pkgs.glibc}/lib/ld-linux-x86-64.so.2 --help 2>/dev/null | grep "(supported, searched)")


        Check CPU config:

        $(zgrep -iE 'CONFIG_(GENERIC_CPU(=| is)|X86_64_VERSION|MZEN|MBULLDOZER|MPILEDRIVER|MSTREAMROLLER|MEXCAVATOR|MBOBCAT|MJAGUAR|MK10|MK8SSE3|MATOM|MGOLDMONTPLUS|MSKYLAKE2|MIVYBRIDGE|MICELAKE|MNATIVE_INTEL|MNATIVE_AMD|X86_NATIVE_CPU)' /proc/config.gz 2>/dev/null || true)


        Current disk schedulers:

        $(for disk in /sys/block/*/; do
            [ -f "$disk/queue/scheduler" ] && echo "$(basename "$disk"): $(cat "$disk/queue/scheduler")"
        done)

        Check available schedulers:

        $(fetch_scheds)
        EOF
      '';

      game-performance = pkgs.writeShellScriptBin "game-performance" ''
        PATH="${
          lib.makeBinPath (
            with pkgs;
            [
              power-profiles-daemon
              systemd
              gnugrep
            ]
          )
        }:$PATH"
        if ! command -v powerprofilesctl &>/dev/null; then
            echo "Error: powerprofilesctl not found" >&2
            exit 1
        fi
        if ! powerprofilesctl list | grep -q 'performance:'; then
            exec "$@"
        fi
        if [ -n "$GAME_PERFORMANCE_SCREENSAVER_ON" ]; then
            exec powerprofilesctl launch -p performance \
                -r "Launched with CachyOS game-performance utility" -- "$@"
        else
            exec systemd-inhibit --why "CachyOS game-performance is running" powerprofilesctl launch \
                -p performance -r "Launched with CachyOS game-performance utility" -- "$@"
        fi
      '';

      zink-run = pkgs.writeShellScriptBin "zink-run" ''
        export MESA_LOADER_DRIVER_OVERRIDE=zink
        export GALLIUM_DRIVER=zink
        export __GLX_VENDOR_LIBRARY_NAME=mesa
        if [ -f /run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json ]; then
          export __EGL_VENDOR_LIBRARY_FILENAMES=/run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json
        fi
        exec "$@"
      '';
    in
    {
      environment.variables = {
        MESA_SHADER_CACHE_MAX_SIZE = "12G";
        GSK_RENDERER = "gl";
        NH_SHOW_ACTIVATION_LOGS = "1";
        PROTON_ENABLE_NTSYNC = "1";
        WINE_NT_SYNC = "1";
      };

      environment.systemPackages = [
        topmem
        kerver
        game-performance
        zink-run
      ];

      # --- PAM / Real-Time Limits (@audio) ---
      security.pam.loginLimits = [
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
        {
          domain = "*";
          item = "nofile";
          type = "-";
          value = "1048576";
        }
      ];

      users.groups.audio.members = [ "gui" ];

      # --- Kernel, Módulos & Modprobe ---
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
        extraModprobeConfig = ''
          # Áudio: Desativa powersave para eliminar estalos/cliques e latência no codec de áudio
          options snd_hda_intel power_save=0 power_save_controller=N
        '';
        kernelParams = [
          "amd_pstate=active" # CPPC autônomo para CPUs AMD Ryzen (menor latência de clock)
          "mitigations=off" # Desativa mitigações de CPU para máximo IPC/FPS em jogos
          "zswap.enabled=0" # Garante que o zswap não interfira com o ZRAM
          "nowatchdog" # Desliga watchdogs no boot
        ];
        kernel.sysctl = {
          # CPU & Agendamento
          "kernel.split_lock_mitigate" = 0; # Previne penalidade a split locks em jogos e emulação Wine
          "kernel.unprivileged_userns_clone" = 1; # Necessário para sandboxes modernas (Steam, Flatpak, Chromium)
          "kernel.nmi_watchdog" = 0; # Sem interrupções periódicas de NMI
          "kernel.sched_cfs_bandwidth_slice_us" = 3000; # Reduz latência de agendamento em cgroups
          "kernel.printk" = "3 3 3 3"; # Reduz spam de log no console
          "kernel.kptr_restrict" = 2;

          # Memória & ZRAM (32GB RAM + ZRAM 40%)
          "vm.swappiness" = 150; # Prioriza comprimir páginas frias anônimas no ZRAM
          "vm.vfs_cache_pressure" = 50; # Retém cache VFS (inodes/dentries) na RAM
          "vm.dirty_bytes" = 268435456; # Limite de 256MB para dados dirty (elimina write stutters)
          "vm.dirty_background_bytes" = 67108864; # 64MB inicia flusher em background
          "vm.dirty_writeback_centisecs" = 1500; # 15s intervalo de wakeup dos flushers
          "vm.page-cluster" = 0; # Sem swap readahead (perfeito para páginas individuais no ZRAM)
          "vm.min_free_kbytes" = 1048576; # 1GB de reserva contra memory starvation súbito
          "vm.watermark_boost_factor" = 0; # Elimina picos do kswapd durante alocações rápidas de jogos
          "vm.watermark_scale_factor" = 125; # Suaviza liberação de memória
          "vm.compaction_proactiveness" = 0; # Desativa compactação proativa que gera micro-stutters
          "vm.max_map_count" = 2147483642; # Previne crash por limite de mmap em jogos pesados (Star Citizen, UE5)
          "vm.zone_reclaim_mode" = 0;

          # Rede & BBR TCP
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

        services.rtkit-daemon.serviceConfig.LogLevelMax = "info";

        services.pci-latency = {
          description = "Ajusta timers de latência para periféricos PCI";
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.writeShellScript "pci-latency" ''
              # Reset de latência timer para dispositivos PCI
              ${pkgs.pciutils}/bin/setpci -v -s '*:*' latency_timer=20
              ${pkgs.pciutils}/bin/setpci -v -s '0:0' latency_timer=0

              # Prioridade de latência para placas de som
              ${pkgs.pciutils}/bin/setpci -v -d "*:*:04xx" latency_timer=80
            ''}";
          };
        };

        tmpfiles.rules = [
          # Otimização tcmalloc
          "w! /sys/kernel/mm/transparent_hugepage/defrag - - - - defer+madvise"

          # THP Shrinker (Kernel 6.12+): split THP quando >80% (409/512) zero-filled
          "w! /sys/kernel/mm/transparent_hugepage/khugepaged/max_ptes_none - - - - 409"

          # Limpeza de coredump para 3 dias
          "e /var/lib/systemd/coredump - - - 3d"
        ];
      };

      # --- Regras Udev (Hardware Desktop Alfa) ---
      services = {
        udev = {
          enable = true;
          extraRules = ''
            # atack shark — um symlink por device, senão o segundo HIDRAW falha.
            KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa60", SYMLINK+="xenta-mouse", TAG+="uaccess"
            KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa55", SYMLINK+="xenta-mouse-aux", TAG+="uaccess"

            # Akko Keyboard (WebHID)
            KERNEL=="hidraw*", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", TAG+="uaccess"
            SUBSYSTEM=="usb", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", TAG+="uaccess"

            # Permissões RTC e HPET de baixa latência para grupo audio
            KERNEL=="rtc0", GROUP="audio"
            KERNEL=="hpet", GROUP="audio"

            # Interface de latência CPU DMA de baixa latência para grupo audio
            DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"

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
                ATTRS{id/bus}=="ata", RUN+="${pkgs.hdparm}/bin/hdparm -B 254 -S 0 /dev/%k"

            # ZRAM: Garante swappiness 150 na inicialização da zram0
            ACTION=="change", KERNEL=="zram0", ATTR{initstate}=="1", SYSCTL{vm.swappiness}="150"
          '';
        };

        scx = {
          enable = true;
          scheduler = "scx_lavd";
          package = pkgs.scx.full;
        };

        ananicy = {
          enable = true;
          package = pkgs.ananicy-cpp;
          rulesProvider = pkgs.ananicy-rules-cachyos_git;
        };
      };

      zramSwap = {
        enable = true;
        memoryPercent = 40;
        algorithm = "zstd";
      };
    };
}

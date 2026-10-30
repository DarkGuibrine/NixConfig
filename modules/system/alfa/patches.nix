{ ... }:
{
  hosts.Alfa.nixos =
    {
      lib,
      pkgs,
      ...
    }:
    let
      # --- CachyOS Tools ---
      topmem =
        let
          luaEnv = pkgs.lua.withPackages (ps: [ ps.luv ]);
        in
        pkgs.runCommand "topmem"
          {
            nativeBuildInputs = [ pkgs.makeWrapper ];
            meta.description = "Fast process memory, swap, and KSM monitor";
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

      dlss-swapper = pkgs.writeShellScriptBin "dlss-swapper" ''
        # Force NVIDIA DLSS to use latest presets for SR, RR and framegen + updates dlss dlls via ngx
        export PROTON_ENABLE_NGX_UPDATER=1
        export DXVK_NVAPI_DRS_NGX_DLSS_RR_OVERRIDE=on
        export DXVK_NVAPI_DRS_NGX_DLSS_SR_OVERRIDE=on
        export DXVK_NVAPI_DRS_NGX_DLSS_FG_OVERRIDE=on
        export DXVK_NVAPI_DRS_NGX_DLSS_RR_OVERRIDE_RENDER_PRESET_SELECTION=render_preset_latest
        export DXVK_NVAPI_DRS_NGX_DLSS_SR_OVERRIDE_RENDER_PRESET_SELECTION=render_preset_latest
        exec "$@"
      '';

      dlss-swapper-dll = pkgs.writeShellScriptBin "dlss-swapper-dll" ''
        # Force NVIDIA DLSS to use latest presets for SR, RR and framegen without ngx updater
        export DXVK_NVAPI_DRS_NGX_DLSS_RR_OVERRIDE=on
        export DXVK_NVAPI_DRS_NGX_DLSS_SR_OVERRIDE=on
        export DXVK_NVAPI_DRS_NGX_DLSS_FG_OVERRIDE=on
        export DXVK_NVAPI_DRS_NGX_DLSS_RR_OVERRIDE_RENDER_PRESET_SELECTION=render_preset_latest
        export DXVK_NVAPI_DRS_NGX_DLSS_SR_OVERRIDE_RENDER_PRESET_SELECTION=render_preset_latest
        exec "$@"
      '';
    in
    {
      environment.variables = {
        MESA_SHADER_CACHE_MAX_SIZE = "12G";
        GSK_RENDERER = "gl";
        NH_SHOW_ACTIVATION_LOGS = "1";
      };

      environment.systemPackages = [
        topmem
        kerver
        game-performance
        dlss-swapper
        dlss-swapper-dll
        zink-run
      ];

      # --- PAM / Audio Limits (CachyOS audio-pam-limits) ---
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
      ];

      users.groups.audio.members = [ "gui" ];

      # --- Kernel, Módulos & Sysctl (CachyOS modprobe + sysctl) ---
      boot = {
        modprobeConfig.enable = true;
        kernelModules = [
          "tcp_bbr"
          "ntsync"
        ];
        blacklistedKernelModules = [
          "iTCO_wdt"
          "sp5100_tco"
        ];
        extraModprobeConfig = ''
          # Force using modern amdgpu driver for Southern Islands (GCN 1.0+) and Sea Islands (GCN 2.x)
          options amdgpu si_support=1 cik_support=1
          options radeon si_support=0 cik_support=0

          # NVIDIA driver optimizations
          options nvidia NVreg_InitializeSystemMemoryAllocations=0 NVreg_DynamicPowerManagement=0x02
        '';
        kernelParams = [
          "mitigations=off"
          "zswap.enabled=0"
        ];
        kernel.sysctl = {
          "kernel.split_lock_mitigate" = 0;
          "kernel.unprivileged_userns_clone" = 1;
          "kernel.nmi_watchdog" = 0;
          "kernel.printk" = "3 3 3 3";
          "kernel.kptr_restrict" = 2;
          "net.core.netdev_max_backlog" = 4096;
          "net.core.default_qdisc" = "fq";
          "fs.file-max" = 2097152;
          "net.ipv4.tcp_congestion_control" = "bbr";
          "vm.swappiness" = 150;
          "vm.vfs_cache_pressure" = 50;
          "vm.dirty_bytes" = 268435456; # 256MB hard-cap unwritten dirty data
          "vm.dirty_background_bytes" = 67108864; # 64MB start background flusher
          "vm.dirty_writeback_centisecs" = 1500; # 15s flusher wakeup
          "vm.page-cluster" = 0; # 0 é ideal para ZRAM
          "vm.min_free_kbytes" = 1048576;
        };
      };

      # --- Systemd Otimizações & Tmpfiles (CachyOS systemd + tmpfiles) ---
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
          description = "Adjust latency timers for PCI peripherals";
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.writeShellScript "pci-latency" ''
              # Reset the latency timer for all PCI devices
              ${pkgs.pciutils}/bin/setpci -v -s '*:*' latency_timer=20
              ${pkgs.pciutils}/bin/setpci -v -s '0:0' latency_timer=0

              # Set latency timer for all sound cards
              ${pkgs.pciutils}/bin/setpci -v -d "*:*:04xx" latency_timer=80
            ''}";
          };
        };

        tmpfiles.rules = [
          # Performance para apps que usam tcmalloc
          "w! /sys/kernel/mm/transparent_hugepage/defrag - - - - defer+madvise"

          # THP Shrinker (Kernel 6.12+): split THP quando >80% (409/512) zero-filled
          "w! /sys/kernel/mm/transparent_hugepage/khugepaged/max_ptes_none - - - - 409"

          # Limpeza de coredump de 2 semanas para 3 dias
          "e /var/lib/systemd/coredump - - - 3d"
        ];
      };

      # --- Udev Rules (Hardware pessoal + CachyOS udev) ---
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

            # --- Regras CachyOS ---
            # Audio PM: Desativa snd-hda-intel powersave quando na tomada para evitar estalos
            ACTION=="add", SUBSYSTEM=="sound", KERNEL=="card*", DRIVERS=="snd_hda_intel", TEST!="/run/udev/snd-hda-intel-powersave", \
                RUN+="${pkgs.bash}/bin/bash -c 'touch /run/udev/snd-hda-intel-powersave; \
                    [[ $$(cat /sys/class/power_supply/BAT0/status 2>/dev/null) != \"Discharging\" ]] && \
                    echo $$(cat /sys/module/snd_hda_intel/parameters/power_save) > /run/udev/snd-hda-intel-powersave && \
                    echo 0 > /sys/module/snd_hda_intel/parameters/power_save'"

            SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_ONLINE}=="0", TEST=="/sys/module/snd_hda_intel", \
                RUN+="${pkgs.bash}/bin/bash -c 'echo $$(cat /run/udev/snd-hda-intel-powersave 2>/dev/null || \
                    echo 10) > /sys/module/snd_hda_intel/parameters/power_save'"

            SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_ONLINE}=="1", TEST=="/sys/module/snd_hda_intel", \
                RUN+="${pkgs.bash}/bin/bash -c '[[ $$(cat /sys/module/snd_hda_intel/parameters/power_save) != 0 ]] && \
                    echo $$(cat /sys/module/snd_hda_intel/parameters/power_save) > /run/udev/snd-hda-intel-powersave; \
                    echo 0 > /sys/module/snd_hda_intel/parameters/power_save'"

            # Permissões RTC e HPET de baixa latência para grupo audio
            KERNEL=="rtc0", GROUP="audio"
            KERNEL=="hpet", GROUP="audio"

            # SATA Active Link Power Management: max_performance elimina stalls de latência
            ACTION=="add", SUBSYSTEM=="scsi_host", KERNEL=="host*", \
                ATTR{link_power_management_supported}=="1", \
                ATTR{link_power_management_policy}=="*", \
                ATTR{link_power_management_policy}="max_performance"

            # Otimização de I/O Schedulers
            ACTION=="add|change", KERNEL=="sd[a-z]*", ATTR{queue/rotational}=="1", \
                ATTR{queue/scheduler}="bfq"
            ACTION=="add|change", KERNEL=="sd[a-z]*|mmcblk[0-9]*", ATTR{queue/rotational}=="0", \
                ATTR{queue/scheduler}="mq-deadline"
            ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/rotational}=="0", \
                ATTR{queue/scheduler}="kyber"

            # Desativa spin-down APM em discos rígidos ATA
            ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", \
                ATTRS{id/bus}=="ata", RUN+="${pkgs.hdparm}/bin/hdparm -B 254 -S 0 /dev/%k"

            # Gerenciamento de runtime PM para drivers NVIDIA
            ACTION=="add|bind", SUBSYSTEM=="pci", DRIVERS=="nvidia", \
                ATTR{vendor}=="0x10de", ATTR{class}=="0x03[0-9]*", \
                TEST=="power/control", ATTR{power/control}="auto"
            ACTION=="remove|unbind", SUBSYSTEM=="pci", DRIVERS=="nvidia", \
                ATTR{vendor}=="0x10de", ATTR{class}=="0x03[0-9]*", \
                TEST=="power/control", ATTR{power/control}="on"

            # Interface de latência CPU DMA de baixa latência para grupo audio
            DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"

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

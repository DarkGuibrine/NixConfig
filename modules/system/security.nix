{ config, ... }:
{
  flake.modules.nixos.security = {
    programs.ssh.knownHosts = {
      "github.com".publicKey =
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
      "gitlab.com".publicKey =
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAfuCHKVTjquxvt6CM6tdG4SLp1Btn/nOeHHE5UOzRdf";
      "git.sr.ht".publicKey =
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMZvRd4EtM7R+IHVMWmDkVU3VLQTSwQDSAvW0t2Tkj60";
    };

    boot.kernel.sysctl = {
      "kernel.kptr_restrict" = 2;
      "kernel.dmesg_restrict" = 1;
      "kernel.yama.ptrace_scope" = 1;
      "fs.suid_dumpable" = 0;
      "net.ipv4.tcp_rfc1337" = 1;
      "net.ipv4.conf.all.accept_redirects" = 0;
      "net.ipv4.conf.default.accept_redirects" = 0;
      "net.ipv6.conf.all.accept_redirects" = 0;
      "net.ipv6.conf.default.accept_redirects" = 0;
      "net.ipv4.conf.all.send_redirects" = 0;
      "net.ipv4.conf.default.send_redirects" = 0;
      "net.ipv4.tcp_syncookies" = 1;
      "net.ipv4.conf.all.accept_source_route" = 0;
      "net.ipv6.conf.all.accept_source_route" = 0;
      "net.ipv4.icmp_ignore_bogus_error_responses" = 1;
    };

    services = {
      openssh = {
        enable = true;
        openFirewall = false;
        settings = {
          PermitRootLogin = "no";
          PasswordAuthentication = false;
          PermitEmptyPasswords = false;
          KbdInteractiveAuthentication = false;
          X11Forwarding = false;
          MaxAuthTries = 3;
          MaxSessions = 4;
          LoginGraceTime = 30;
          AllowTcpForwarding = "no";
          AllowAgentForwarding = "no";
          AllowStreamLocalForwarding = "no";
          PermitTunnel = "no";
          PermitUserEnvironment = false;
          ClientAliveInterval = 60;
          ClientAliveCountMax = 3;
        };
      };

      # A jail de sshd já vem por padrão com o openssh ligado.
      # O ignoreIP protege contra auto-ban na malha NetBird (100.64.0.0/10).
      fail2ban = {
        enable = true;
        ignoreIP = [
          "127.0.0.0/8"
          "::1"
          config.inventory.netbirdCidr
        ];
        bantime-increment = {
          enable = true;
          maxtime = "48h";
        };
      };
    };

    # Cliente SSH declarativo em todas as máquinas (usuários padrão e porta 222 do Forgejo)
    programs.ssh.extraConfig = ''
      Host omega
        HostName ${config.inventory.netbirdIps.omega}
        User nixos
        IdentitiesOnly yes
        ServerAliveInterval 60
        ServerAliveCountMax 3

      Host Alfa alfa
        HostName ${config.inventory.netbirdIps.alfa}
        User gui
        IdentitiesOnly yes
        ServerAliveInterval 60
        ServerAliveCountMax 3

      Host git.${config.inventory.domain}
        Port 222
        User git
        IdentitiesOnly yes
    '';

    networking.hosts = {
      "${config.inventory.netbirdIps.omega}" = [ "omega" ];
      "${config.inventory.netbirdIps.alfa}" = [ "alfa" ];
    };

    security = {
      sudo.enable = false;
      sudo-rs = {
        enable = true;
        execWheelOnly = true;
        wheelNeedsPassword = true;
      };
    };
  };
}

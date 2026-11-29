{ config, ... }:
{
  nixos.security = {
    services = {
      # SSH Hardening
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

      # Fail2Ban - Proteção contra brute-force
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
        ServerAliveInterval 60
        ServerAliveCountMax 3

      Host Alfa alfa
        HostName ${config.inventory.netbirdIps.alfa}
        User gui
        ServerAliveInterval 60
        ServerAliveCountMax 3

      Host git.${config.inventory.domain}
        Port 222
        User git
    '';

    networking.hosts = {
      "${config.inventory.netbirdIps.omega}" = [ "omega" ];
      "${config.inventory.netbirdIps.alfa}" = [ "alfa" ];
    };

    # Sudo - Usando sudo-rs (Rust)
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

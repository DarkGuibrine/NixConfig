let
  common = {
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
          "100.64.0.0/10" # faixa do NetBird (inclui o overlay 100.104.0.0/16)
        ];
        bantime-increment = {
          enable = true;
          maxtime = "48h";
        };
      };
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
in
{
  hosts = {
    Alfa.nixos = common;
    omega.nixos = common;
  };
}

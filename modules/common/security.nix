{ ... }:
let
  common = {
    services.openssh = {
      enable = true;
      openFirewall = false;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        PermitEmptyPasswords = false;
        KbdInteractiveAuthentication = false;
        X11Forwarding = false;
        MaxAuthTries = 3;
      };
    };
    # A jail de sshd já vem por padrão com o openssh ligado. O ignoreIP
    # protege contra auto-ban: no omega o SSH só abre em wt0, então um ban ali
    # deixa a máquina sem acesso.
    services.fail2ban = {
      enable = true;
      ignoreIP = [
        "100.64.0.0/10" # faixa do NetBird (inclui o overlay 100.104.0.0/16)
      ];
    };
    security.sudo.enable = false;
    security.sudo-rs = {
      enable = true;
      execWheelOnly = true;
      wheelNeedsPassword = true;
    };
  };
in
{
  hosts.Alfa.nixos = common;
  hosts.omega.nixos = common;
}

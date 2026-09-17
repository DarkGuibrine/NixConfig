# Endurecimento base: SSH sem senha/root, fail2ban e sudo-rs.
# sudo-rs é reescrita em Rust do sudo, usa as mesmas regras do /etc/sudoers.
{ ... }:
{
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      PermitEmptyPasswords = false;
      KbdInteractiveAuthentication = false;
      X11Forwarding = false;
      MaxAuthTries = 3;
    };
  };
  services.fail2ban.enable = true;
  # sudo-rs no lugar do sudo clássico (compatível, regras iguais).
  security.sudo.enable = false;
  security.sudo-rs = {
    enable = true;
    execWheelOnly = true;
    wheelNeedsPassword = true;
  };
}

{
  hostname = "omega"; # Replace with your desired hostname.
  username = "nixos"; # Replace with your desired username.
  sshKey = [
    # chaves autorizadas (acesso SSH sem senha para estes donos)
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHr63aXlTSmorypxb689ApdqjEmyTKJbLtelYsvQpBdu darkgui@protonmail.com"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJZyQIEUCZPUJBocZGx/MUq/WWRSP6O1+rOB2kWHV6Lm u0_a369@localhost"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINQmhMhs1d3o0ZUS2a5i/0fsgg8FgSqCTCABhpc7hyxd"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBt8ohGbOnrYnmrBXIbun+TaDwQ+PFCqdoEas/vkY3qi gui@Alfa"
  ]; # Replace with your SSH public key.
  locale = "pt_BR.UTF-8";
  timezone = "America/Bahia";
}

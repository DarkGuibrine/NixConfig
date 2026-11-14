{
  hosts.Alfa.nixos =
    { inventory, ... }:
    {
      # Agente Beszel com coleta de GPU Intel Arc B570 (xe -> intel_sysfs), S.M.A.R.T., ZFS, Docker e systemd
      services.beszel.agent = {
        enable = true;
        smartmon.enable = true;
        environment = {
          LISTEN = "${inventory.netbirdIps.alfa}:45876";
          KEY = inventory.sshKeys.admin;
          GPU_COLLECTOR = "intel_sysfs";
        };
      };

      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 45876 ];
    };
}

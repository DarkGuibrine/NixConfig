{
  hosts.Alfa.nixos =
    { inventory, ... }:
    {
      # Galeria de fotos/vídeos com ML acelerado via VA-API/OpenCL na GPU Intel Arc B570
      # Vinculado apenas ao IP da malha NetBird (seguro no boot graças a ip_nonlocal_bind = 1)
      services.immich = {
        enable = true;
        host = inventory.netbirdIps.alfa;
        port = 2283;
        mediaLocation = "/var/lib/immich";
        accelerationDevices = [ "/dev/dri/renderD128" ];
      };

      users.users.immich.extraGroups = [
        "video"
        "render"
      ];

      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 2283 ];
    };
}

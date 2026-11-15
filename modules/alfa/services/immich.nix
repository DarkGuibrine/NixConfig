{
  hosts.Alfa.nixos = {
    # Galeria de fotos/vídeos com ML acelerado via VA-API/OpenCL na GPU Intel Arc B570
    services.immich = {
      enable = true;
      host = "0.0.0.0";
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

{
  hosts.omega.nixos = {
    virtualisation = {
      podman = {
        enable = true;
        dockerCompat = true;
        dockerSocket.enable = true;
        autoPrune = {
          enable = true;
          dates = "weekly";
        };
        defaultNetwork.settings.dns_enabled = false;
      };

      oci-containers.backend = "podman";
    };
  };
}

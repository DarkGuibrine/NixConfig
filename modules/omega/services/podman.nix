{
  hosts.omega.nixos = {
    virtualisation = {
      podman = {
        enable = true;
        defaultNetwork.settings.dns_enabled = false;
      };

      oci-containers.backend = "podman";
    };
  };
}

{
  flake.modules.nixos.docker = {
    virtualisation.docker = {
      enable = true;
      autoPrune.enable = true;
      daemon.settings = {
        "no-new-privileges" = true;
        "userland-proxy" = false;
        log-driver = "json-file";
        log-opts = {
          "max-size" = "20m";
          "max-file" = "3";
        };
      };
    };
  };
}

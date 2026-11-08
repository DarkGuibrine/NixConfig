{
  roles.docker.nixos = {
    virtualisation.docker = {
      enable = true;
      autoPrune.enable = true;
      daemon.settings = {
        log-driver = "json-file";
        log-opts = {
          "max-size" = "20m";
          "max-file" = "3";
        };
      };
    };
  };
}

{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  sops = {
    defaultSopsFile = ./../../../../../secrets/hermes.yaml;
    age.keyFile = "/home/gui/.config/sops/age/keys.txt";
    secrets."hermes-env" = {
      format = "yaml";
    };
  };

  services.hermes-agent = {
    enable = true;
    environmentFiles = [ config.sops.secrets."hermes-env".path ];
    addToSystemPackages = true;
    settings = {
      model.default = "opencode/deepseek-v4-flash-free";
      toolsets = [ "all" ];
      terminal = {
        backend = "local";
        timeout = 180;
      };
      memory = {
        memory_enabled = true;
        user_profile_enabled = true;
      };
      display = {
        compact = false;
        personality = "kawaii";
      };
    };
  };

  imports = [
    inputs.hermes-agent.nixosModules.default
  ];

}

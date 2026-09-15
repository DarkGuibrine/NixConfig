{ inputs, ... }:
{
  imports = [
    inputs.hermes-agent.homeManagerModules.default
  ];

  programs.hermes-agent = {
    enable = true;
    desktop.enable = true;
  };

  services.hermes-agent = {
    enable = true;
    settings = {
      model = {
        provider = "opencode-free";
        default = "muse-spark-1.3-contributor-free";
      };
      fallback_providers = [
        {
          provider = "opencode-free";
          model = "nemotron-3.5-lightning-free";
        }
        {
          provider = "opencode-free";
          model = "mimo-v2.5-free";
        }
      ];
    };
  };
}

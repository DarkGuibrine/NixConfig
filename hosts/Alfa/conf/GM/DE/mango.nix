{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  programs.mango = {
    enable = true;
  };

  environment.systemPackages = with pkgs; [
    # grim
    # slurp
    # wl-clipboard
    # wayfreeze
    #
  ];

  programs.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "mango";
      keyboard.layout = "us";
    };
  };

  services.greetd = {
    settings = {
      initial_session = {
        command = "mango";
        user = "gui"; # auto-login on first start, no password required
      };
    };
  };

  imports = [
    inputs.mangowm.nixosModules.mango
    inputs.noctalia-greeter.nixosModules.default
    ./noctalia.nix
  ];

}

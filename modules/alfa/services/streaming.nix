{ ... }:
{
  hosts.Alfa.nixos =
    {
      inputs,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.punktfunk.nixosModules.default
      ];

      environment.systemPackages = with pkgs; [
        android-tools
        scrcpy
      ];

      programs.gpu-screen-recorder = {
        enable = true;
        ui.enable = false;
      };

      services.punktfunk = {
        host = {
          enable = true;
          users = [ "gui" ];
          openFirewall = true;
          autoStart = true;
          desktopSession = false; # Para compositores Wayland como Umbriel, não atrelar ao graphical-session.target
          gamestream = true; # Permite pareamento com clientes Moonlight além do cliente nativo Punktfunk
        };

        client = {
          enable = true;
          openFirewall = true;
        };
      };
    };
}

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

      services.sunshine = {
        enable = true;
        autoStart = true;
        capSysAdmin = true;
        openFirewall = true;
      };

      #services.punktfunk = {
      #  host = {
      #    enable = true;
      #    users = [ "gui" ];
      #    openFirewall = true;
      #    autoStart = true;
      #    desktopSession = true;
      #    gamestream = false;
      #  };

      #  client = {
      #    enable = true;
      #    openFirewall = true;
      #  };
      #};
    };
}

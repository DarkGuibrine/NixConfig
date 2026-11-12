_: {
  hosts.Alfa.nixos =
    {
      pkgs,
      ...
    }:
    {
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
    };
}

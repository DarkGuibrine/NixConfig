_: {
  flake.modules.nixos.alfa =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        android-tools
        scrcpy
      ];

      programs.gpu-screen-recorder = {
        enable = true;
        ui.enable = false;
      };
    };
}

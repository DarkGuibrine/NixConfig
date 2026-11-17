_: {
  hosts.Alfa.nixos =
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

      # Sunshine restrito à malha NetBird (wt0) para não expor a Web UI (:47990) em LANs não-confiáveis
      services.sunshine = {
        enable = true;
        autoStart = true;
        capSysAdmin = true;
        openFirewall = false;
      };

      networking.firewall.interfaces.wt0 = {
        allowedTCPPorts = [
          47984
          47989
          47990
          48010
        ];
        allowedUDPPortRanges = [
          {
            from = 47998;
            to = 48000;
          }
        ];
        allowedUDPPorts = [
          48002
          48010
        ];
      };
    };
}

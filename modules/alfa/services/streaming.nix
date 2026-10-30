{ config, lib, ... }:
let
  isUmbriel = config.desktop == "umbriel";
in
{
  hosts.Alfa.nixos =
    {
      inputs,
      pkgs,
      ...
    }:
    let
      umbrielPkg = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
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
        openFirewall = true;
        settings = {
          capture = "wlr";
          encoder = "vaapi";
          adapter_name = "/dev/dri/renderD128";
          hevc_mode = 3;
          av1_mode = 3;
          vaapi_rc = "vbr_latency";
          vaapi_quality = "speed";
          fec_percentage = 1;
          system_tray = "disabled";
        };
        applications = {
          env.PATH = lib.makeBinPath (
            [
              pkgs.gamescope_git
              pkgs.steam
            ]
            ++ lib.optional isUmbriel umbrielPkg
          );
          apps =
            lib.optionals isUmbriel [
              {
                name = "Desktop";
                cmd = [ { detached = "${umbrielPkg}/bin/umbriel msg spawn $SHELL -l"; } ];
                auto-detach = "true";
              }
            ]
            ++ [
              {
                name = "Steam Big Picture";
                cmd = [
                  {
                    detached = "${pkgs.steam}/bin/steam -bigpicture";
                    environment = {
                      PROTON_ENABLE_WAYLAND = "1";
                      SDL_VIDEODRIVER = "wayland,x11";
                    };
                  }
                ];
                auto-detach = "true";
              }
              {
                name = "Game 0 (gamescope)";
                cmd = [
                  {
                    detached = "${pkgs.gamescope_git}/bin/gamescope --mangoapp --expose-wayland --adaptive-sync ${pkgs.steam}/bin/steam -gameid 0";
                  }
                ];
                auto-detach = "true";
              }
            ];
        };
      };
    };
}

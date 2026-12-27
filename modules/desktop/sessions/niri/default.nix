{ inputs, ... }:
{
  flake.modules.nixos.desktop-niri =
    { pkgs, ... }:
    {
      services.greetd.settings.initial_session.command = "niri-session";

      imports = [ inputs.niri.nixosModules.niri-nix ];

      nixpkgs.overlays = [ inputs.niri.overlays.niri-nix ];

      programs.niri = {
        enable = true;
        package = pkgs.niri-unstable;
        useNautilus = false;
        withUWSM = false;
        withXDG = true;
      };

      xdg.portal = {
        extraPortals = [ pkgs.xdg-desktop-portal-wlr ];
        config.common = {
          default = "*";
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
        };
      };

      services.displayManager.noctalia-greeter.settings.session.default = "niri";

      nix.settings = {
        substituters = [ "https://niri-nix.cachix.org?priority=40" ];
        trusted-public-keys = [
          "niri-nix.cachix.org-1:SvFtqpDcf7Sm1SMJdby1/+Y+6f3Yt3/3PMcSTKPJNJ0="
        ];
      };
    };
  flake.modules.homeManager.desktop-niri =
    {
      osConfig,
      config,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.niri.homeModules.niri-nix
        inputs.niri.homeModules.stylix
      ];

      # Ordena o Noctalia depois do compositor ficar pronto (e encerra junto).
      wayland.systemd.target = "niri-session.target";

      stylix.targets.niri.enable = true;

      wayland.windowManager.niri = {
        enable = true;
        package = pkgs.niri-unstable;
        settings = {
          prefer-no-csd = [ ];
          hotkey-overlay.skip-at-startup = [ ];
          clipboard.disable-primary = [ ];
          blur = {
            passes = 3;
            offset = 3.0;
            noise = 0.02;
            saturation = 1.5;
          };
          layout = {
            gaps = 2;
            background-color = "#${config.lib.stylix.colors.base00}";
            border.off = [ ];
            focus-ring.width = 1;
            preset-column-widths._children = [
              { proportion = 0.33333; }
              { proportion = 0.5; }
              { proportion = 0.66667; }
              { fixed = 1280; }
            ];
            default-column-width.proportion = 0.5;
            always-center-single-column = [ ];
            tab-indicator = {
              hide-when-single-tab = [ ];
              place-within-column = [ ];
            };
            shadow = {
              softness = 30;
              spread = 5;
              offset._props = {
                x = 0;
                y = 5;
              };
              color = "#00000070";
            };
          };
          input = {
            keyboard = {
              xkb = {
                layout = "us";
                variant = "altgr-intl";
              };
              numlock = [ ];
            };
            mouse = {
              accel-speed = 0.2;
              accel-profile = "flat";
              scroll-factor = 1.0;
            };
            mod-key = "Alt";
            mod-key-nested = "Alt";
          };
          animations = {
            "window-open" = {
              duration-ms = 200;
              curve = "ease-out-cubic";
            };
            "window-close" = {
              duration-ms = 200;
              curve = "ease-out-cubic";
            };
            "window-movement" = {
              duration-ms = 150;
              curve = "ease-out-cubic";
            };
            "workspace-switch" = {
              duration-ms = 150;
              curve = "ease-out-cubic";
            };
            "horizontal-view-movement" = {
              duration-ms = 150;
              curve = "ease-out-cubic";
            };
            "window-resize" = {
              duration-ms = 150;
              curve = "ease-out-cubic";
            };
            "overview-open-close".spring._props = {
              damping-ratio = 1.0;
              stiffness = 800;
              epsilon = 0.0001;
            };
            "screenshot-ui-open" = {
              duration-ms = 200;
              curve = "ease-out-quad";
            };
            "config-notification-open-close".spring._props = {
              damping-ratio = 0.6;
              stiffness = 1000;
              epsilon = 0.001;
            };
          };
          debug."honor-xdg-activation-with-invalid-serial" = [ ];
          output = [
            {
              _args = [ osConfig.host.monitor.name ];
              inherit (osConfig.host.monitor) mode;
              scale = 1.0;
              focus-at-startup = [ ];
              variable-refresh-rate._props."on-demand" = true;
            }
          ];
        };
      };
    };
}

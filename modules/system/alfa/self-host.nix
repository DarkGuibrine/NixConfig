{ ... }:
{
  flake-file.inputs.punktfunk.url = "git+https://git.unom.io/unom/punktfunk?ref=nix-stable";

  hosts.Alfa.nixos =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    # Pacote do flake (cacheado em umbriel.cachix.org) em vez de pkgs.umbriel
    let
      umbrielPkg = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      imports = [
        inputs.punktfunk.nixosModules.default
      ];

      networking.firewall.trustedInterfaces = [ "wt0" ];

      boot.kernel.sysctl = {
        "net.ipv6.conf.all.forwarding" = true;
      };

      users.users.gui.extraGroups = [
        "docker"
        "video"
        "render"
      ];

      virtualisation.docker = {
        storageDriver = "zfs";
        daemon.settings = {
          storage-opts = [ "zfs.fsname=zpool/docker" ];
        };
      };

      # `bindsTo` (e não `requires`) para o docker não escrever no diretório de
      # fallback do zpool enquanto o pool está fora.
      systemd.services.docker = {
        bindsTo = [ "zfs-mount.service" ];
        after = [ "zfs-mount.service" ];
      };

      services.punktfunk.host = {
        enable = false;
        users = [ "gui" ];
        autoStart = false;
        openFirewall = false;
        desktopSession = false;
        settings = {
          RUST_LOG = "info";
        };
      };

      systemd.user.services.punktfunk-scripting.environment.PUNKTFUNK_PLUGIN_SANDBOX = "off";

      systemd.user.tmpfiles.rules = [
        "d %h/.config/punktfunk/plugin-state 0700 %U %U -"
      ];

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
        applications.env = {
          PATH = lib.makeBinPath [
            pkgs.gamescope
            pkgs.steam
            umbrielPkg
          ];
        };
        applications.apps = [
          {
            name = "Desktop";
            cmd = [ { detached = "${umbrielPkg}/bin/umbriel msg spawn:$SHELL -l"; } ];
            auto-detach = "true";
          }
          {
            name = "Steam Big Picture";
            cmd = [
              {
                detached = "${pkgs.steam}/bin/steam -bigpicture";
                environment = {
                  "PROTON_ENABLE_WAYLAND" = "1";
                  "SDL_VIDEODRIVER" = "wayland";
                };
              }
            ];
            auto-detach = "true";
          }
          {
            name = "Game 0 (gamescope)";
            cmd = [
              {
                detached = "${pkgs.gamescope}/bin/gamescope --mangoapp --expose-wayland --adaptive-sync ${pkgs.steam}/bin/steam -gameid 0";
              }
            ];
            auto-detach = "true";
          }
        ];
      };
    };
}

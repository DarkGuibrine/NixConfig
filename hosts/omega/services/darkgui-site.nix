{ inputs, ... }:
let
  port = 8095;
in
{
  flake.modules.nixos.omega =
    { config, pkgs, ... }:
    let
      site = pkgs.buildNpmPackage {
        pname = "darkgui-site";
        version = "1.0.0";
        src = inputs.darkgui-site;
        nodejs = pkgs.nodejs_24;
        npmDepsHash = "sha256-6Kc5iNnY09s5XXHRoZLC+/YElMzMNppQonCGLinalms=";
        dontNpmBuild = true;
        installPhase = ''
          runHook preInstall
          mkdir -p $out/share
          cp -r . $out/share/darkgui-site
          runHook postInstall
        '';
      };

      image = pkgs.dockerTools.buildLayeredImage {
        name = "localhost/darkgui-site";
        tag = "latest";
        contents = [
          site
          pkgs.nodejs_24
        ];
        fakeRootCommands = ''
          mkdir -p data
          chown 1000:1000 data
        '';
        config = {
          Cmd = [
            "${pkgs.nodejs_24}/bin/node"
            "${site}/share/darkgui-site/src/main.js"
          ];
          WorkingDir = "${site}/share/darkgui-site";
          User = "1000:1000";
          ExposedPorts."3000/tcp" = { };
          Volumes."/data" = { };
          Env = [
            "NODE_ENV=production"
            "HOST=0.0.0.0"
            "PORT=3000"
            "DATA_DIR=/data"
          ];
        };
      };
    in
    {
      sops = {
        secrets."darkgui-site/admin_password_hash" = { };
        templates."darkgui-site.env" = {
          content = ''
            ADMIN_PASSWORD_HASH=${config.sops.placeholder."darkgui-site/admin_password_hash"}
            COOKIE_SECURE=true
          '';
          restartUnits = [ "darkgui-site.service" ];
        };
      };

      systemd = {
        tmpfiles.rules = [
          "d /var/lib/darkgui-site 0750 1000 1000 -"
        ];

        services.darkgui-site-image = {
          description = "Carrega a imagem Nix do darkgui-site no podman";
          requiredBy = [ "darkgui-site.service" ];
          before = [ "darkgui-site.service" ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${pkgs.podman}/bin/podman load -i ${image}";
          };
        };

        services.darkgui-site = {
          requires = [ "darkgui-site-image.service" ];
          after = [ "darkgui-site-image.service" ];
          restartTriggers = [ image ];
        };
      };

      virtualisation.quadlet.containers.darkgui-site = {
        autoStart = true;
        unitConfig.OnFailure = "backup-failure-notify@%n.service";
        containerConfig = {
          image = "localhost/darkgui-site:latest";
          pull = "never";
          user = "1000:1000";
          publishPorts = [ "127.0.0.1:${toString port}:3000" ];
          volumes = [ "/var/lib/darkgui-site:/data" ];
          environments.TZ = "America/Bahia";
          environmentFiles = [ config.sops.templates."darkgui-site.env".path ];
          dropCapabilities = [ "ALL" ];
          noNewPrivileges = true;
        };
      };
    };
}

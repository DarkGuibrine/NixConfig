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

      users = {
        groups.darkgui-site = { };
        users.darkgui-site = {
          isSystemUser = true;
          group = "darkgui-site";
          home = "/var/lib/darkgui-site";
        };
      };

      systemd = {
        tmpfiles.rules = [
          "d /var/lib/darkgui-site 0750 darkgui-site darkgui-site -"
          "Z /var/lib/darkgui-site - darkgui-site darkgui-site -"
        ];

        services.darkgui-site = {
          description = "darkgui.com.br web server";
          wantedBy = [ "multi-user.target" ];
          after = [ "network.target" ];
          unitConfig.OnFailure = "backup-failure-notify@%n.service";
          environment = {
            NODE_ENV = "production";
            HOST = "127.0.0.1";
            PORT = toString port;
            DATA_DIR = "/var/lib/darkgui-site";
            TZ = "America/Bahia";
          };
          serviceConfig = {
            User = "darkgui-site";
            Group = "darkgui-site";
            WorkingDirectory = "${site}/share/darkgui-site";
            ExecStart = "${pkgs.nodejs_24}/bin/node ${site}/share/darkgui-site/src/main.js";
            EnvironmentFile = config.sops.templates."darkgui-site.env".path;
            Restart = "on-failure";
            RestartSec = "5s";
            NoNewPrivileges = true;
            PrivateTmp = true;
            ProtectSystem = "strict";
            ProtectHome = true;
            ReadWritePaths = [ "/var/lib/darkgui-site" ];
            CapabilityBoundingSet = "";
            LockPersonality = true;
            # V8/Node JIT exige páginas RWX.
            MemoryDenyWriteExecute = false;
          };
        };
      };
    };
}

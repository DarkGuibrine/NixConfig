# Serviços que continuam como container, mas declarados no Nix.
#
# Motivo de cada um ficar em container em vez de serviço nativo:
#   * minepanel / portainer / dockhand / nextcloud-aio -> dependem do
#     /var/run/docker.sock para criar outros containers;
#   * plurrchat / fp-dash -> imagens construídas a partir de um Dockerfile
#     próprio, que não existe no nixpkgs;
#   * minecraft -> itzg/minecraft-server, que empacota o vanilla server com
#     uma interface de configuração bem mais rica que o `services.minecraft-server`;
#   * offen/docker-volume-backup -> sem módulo NixOS equivalente.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf mkMerge optional;

  cfg = config.selfHost;
  data = n: "${cfg.dataDir}/${n}";
  secrets = n: "${cfg.secretsDir}/${n}";

  dir = n: {
    systemd.tmpfiles.rules = [ "d ${data n} 0755 root root - -" ];
  };
in
{
  config.hosts.omega.nixos = mkMerge [
    # --- Dashdot: métricas do host ----------------------------------------
    (mkIf cfg.enable.dashdot (
      dir "dashdot"
      // {
        virtualisation.oci-containers.containers.dashdot = {
          image = "mauricenino/dashdot:latest";
          autoStart = true;
          # Lê /proc e /sys do host para o painel.
          privileged = true;
          ports = [ "127.0.0.1:82:3001" ];
          volumes = [ "/:/mnt/host:ro" ];
        };
      }
    ))

    # --- MinePanel: painel de servidores Minecraft -------------------------
    (mkIf cfg.enable.minepanel (
      dir "minepanel"
      // {
        virtualisation.oci-containers.containers = {
          minepanel-backend = {
            image = "ketbom/minepanel-backend:latest";
            autoStart = true;
            ports = [ "127.0.0.1:8091:8091" ];
            environment = {
              NODE_ENV = "production";
              FRONTEND_URL = "http://127.0.0.1:3002";
              JWT_EXPIRES_IN = "2d";
              ALLOW_INSECURE_AUTH_COOKIES = "false";
              BASE_DIR = data "minepanel";
              COMPOSE_PROJECT = "minepanel";
            };
            environmentFiles = [ (secrets "minepanel-backend.env") ];
            volumes = [
              "${data "minepanel"}/servers:/app/servers"
              "${data "minepanel"}/data:/app/data"
              "/var/run/docker.sock:/var/run/docker.sock"
            ];
          };

          minepanel-frontend = {
            image = "ketbom/minepanel-frontend:latest";
            autoStart = true;
            dependsOn = [ "minepanel-backend" ];
            ports = [ "127.0.0.1:3002:3000" ];
            environment = {
              NEXT_PUBLIC_BACKEND_URL = "http://127.0.0.1:8091";
              NEXT_PUBLIC_DEFAULT_LANGUAGE = "pt";
            };
          };
        };
      }
    ))

    # --- mc-router: roteia Minecraft por hostname --------------------------
    (mkIf (cfg.enable.minepanel && cfg.enable.mcRouter) (
      dir "mc-router"
      // {
        virtualisation.oci-containers.containers.mc-router = {
          image = "itzg/mc-router:1.39.1";
          autoStart = true;
          ports = [ "25565:25565/tcp" ];
          environment.ROUTES_CONFIG = "/data/routes.json";
          environment.ROUTES_CONFIG_WATCH = "true";
          volumes = [ "${data "mc-router"}:/data" ];
        };
      }
    ))

    # --- PlurrChat --------------------------------------------------------
    (mkIf cfg.enable.plurrchat (
      dir "plurrchat"
      // {
        virtualisation.oci-containers.containers.PlurrChat = {
          # Substitui o `build: .` do compose: a imagem é construída com
          # buildah a partir do Dockerfile versionado no repositório.
          image = "localhost/plurrchat:latest";
          autoStart = true;
          ports = [
            "7777:7777/udp"
            "7777:7777/tcp"
          ];
          volumes = [ "${data "plurrchat"}:/app/data" ];
          preRunExtraOptions = [
            "--pull=never"
          ];
        };
      }
    ))

    # --- fp-no-dash -------------------------------------------------------
    (mkIf cfg.enable.fpDash (
      dir "fp-dash"
      // {
        virtualisation.oci-containers.containers.fp-dash = {
          image = "localhost/fp-no-dash:latest";
          autoStart = true;
          ports = [
            "8089:8089/udp"
            "8089:8089/tcp"
          ];
          volumes = [ "${data "fp-dash"}:/app/data" ];
          preRunExtraOptions = [
            "--pull=never"
          ];
        };
      }
    ))

    # --- Seanime + Transmission -------------------------------------------
    (mkIf cfg.enable.seanime (
      dir "seanime"
      // {
        virtualisation.oci-containers.containers.seanime = {
          image = "ju1js/seanime:latest";
          autoStart = true;
          user = "1000:1000";
          environment = {
            SEANIME_EXTERNAL_URL = "https://anime.darkgui.com.br/";
            SEANIME_SERVER_HOST = "127.0.0.1";
            SEANIME_SERVER_PORT = 43211;
          };
          volumes = [
            "${data "seanime"}/config:/home/seanime/.config/Seanime"
            "${data "seanime"}/data:/data"
          ];
          ports = [ "127.0.0.1:43211:43211" ];
        };
      }
    ))

    # --- Nextcloud All-in-One ---------------------------------------------
    (mkIf cfg.enable.nextcloudAio (
      dir "nextcloud-aio"
      // {
        virtualisation.oci-containers.containers = {
          nextcloud-aio-mastercontainer = {
            image = "nextcloud/all-in-one:latest";
            autoStart = true;
            ports = [
              "127.0.0.1:8086:8086"
              "127.0.0.1:11000:11000"
            ];
            environment.APACHE_PORT = "11000";
            # O AIO orquestra os containers dele via o socket do docker.
            volumes = [
              "/var/run/docker.sock:/var/run/docker.sock:ro"
              "${data "nextcloud-aio"}:/mnt/docker-aio-config"
            ];
          };
        };
      }
    ))

    # --- Portainer --------------------------------------------------------
    (mkIf cfg.enable.portainer (
      dir "portainer"
      // {
        virtualisation.oci-containers.containers.portainer = {
          image = "portainer/portainer-ce:sts";
          autoStart = true;
          ports = [ "127.0.0.1:9443:9443" ];
          volumes = [
            "/var/run/docker.sock:/var/run/docker.sock"
            "${data "portainer"}:/data"
          ];
        };
      }
    ))

    # --- Dockhand ---------------------------------------------------------
    (mkIf cfg.enable.dockhand (
      dir "dockhand"
      // {
        virtualisation.oci-containers.containers.dockhand = {
          image = "fnsys/dockhand:latest";
          autoStart = true;
          ports = [ "127.0.0.1:3005:3000" ];
          volumes = [
            "/var/run/docker.sock:/var/run/docker.sock"
            "${data "dockhand"}:/app/data"
          ];
        };
      }
    ))

    # --- Minecraft (itzg) -------------------------------------------------
    (mkIf cfg.enable.minecraft (
      dir "minecraft"
      // {
        virtualisation.oci-containers.containers.minecraft = {
          image = "itzg/minecraft-server:latest";
          autoStart = true;
          ports = [ "25565:25565/tcp" ];
          environment = {
            EULA = "TRUE";
            TYPE = "VANILLA";
          };
          environmentFiles = [ (secrets "minecraft.env") ];
          volumes = [ "${data "minecraft"}/data:/data" ];
        };
      }
    ))

    # --- Backup de volumes (offen/docker-volume-backup) --------------------
    (mkIf cfg.enable.volumeBackup {
      virtualisation.oci-containers.containers = {
        vaultwarden-backup = {
          image = "offen/docker-volume-backup:v2";
          autoStart = true;
          # Não há dependsOn: o vaultwarden agora é um serviço systemd
          # (services.vaultwarden), não um container gerenciado pelo Nix.
          environment = {
            BACKUP_CRON_EXPRESSION = "0 */6 * * *";
            BACKUP_FILENAME = "vaultwarden-backup-%Y-%m-%dT%H-%M-%S.tar.gz";
            BACKUP_EXCLUDE = ".*/sends/.*";
            BACKUP_REMOTE_PATH = "/backups/vaultwarden";
          };
          environmentFiles = [ (secrets "offen-dropbox.env") ];
          volumes = [
            "/var/lib/vaultwarden:/backup/vaultwarden:ro"
            "${data "backups"}:/archive"
            "/var/run/docker.sock:/var/run/docker.sock:ro"
          ];
        };
      };
      systemd.tmpfiles.rules = [ "d ${data "backups"} 0755 root root - -" ];
    })
  ];
}

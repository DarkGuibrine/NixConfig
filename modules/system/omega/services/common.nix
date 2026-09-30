# Base comum dos serviços self-hosted do omega.
#
# Esta pasta substitui os `docker-compose.yml` de /home/nixos/self-host por
# configuração declarativa. A estratégia é híbrida:
#
#   * serviço com módulo NixOS de primeira classe -> `services.*` nativo
#   * serviço sem módulo (ou que depende do socket do docker) -> OCI container
#     declarado em `virtualisation.oci-containers.containers`
#
# Nenhum segredo vai para o Nix store: tudo é lido de arquivos .env em
# /var/lib/omega/secrets (ver README.md desta pasta para a migração).
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkOption types;

  # Default = o serviço está rodando hoje via docker? Se sim, entra ligado.
  # O resto entra desligado para você ligar depois de migrar o dado.
  on = description: mkOption {
    inherit description;
    type = types.bool;
    default = true;
  };

  off = description: mkOption {
    inherit description;
    type = types.bool;
    default = false;
  };
in
{
  options.selfHost = {
    dataDir = mkOption {
      type = types.str;
      default = "/var/lib/omega";
      description = "Raiz dos dados persistentes dos serviços (bind mounts dos containers).";
    };

    secretsDir = mkOption {
      type = types.str;
      default = "/var/lib/omega/secrets";
      description = ''
        Diretório dos arquivos .env / arquivos de segredo, legíveis só pelo root.
        Ficam FORA do Nix store de propósito: são a ponte para o sops-nix,
        que é o destino final (ver README.md).
      '';
    };

    acmeEmail = mkOption {
      type = types.str;
      default = "darkgui@protonmail.com";
      description = "Contato usado nos certificados ACME do Traefik e do relay NetBird.";
    };

    # --- Interruptores individuais -------------------------------------------
    # Ligar um por vez durante a migração: suba o serviço Nix, confirme que
    # respondeu, e só então desligue o container antigo.

    enable = {
      # ---ligados: estão em produção via docker hoje-------------------------
      nginx = on "Nginx nativo como porta de entrada TLS (reverse proxy + ACME).";
      technitium = on "Technitium DNS Server (substitui o container dns-server).";
      netbird = on "NetBird server (management + signal + dashboard + relay).";
      netbirdClient = on "Cliente NetBird (exit node via gluetun + ProtonVPN).";
      gluetun = on "Gluetun (ProtonVPN WireGuard) + webui de controle.";

      forgejo = on "Forgejo + PostgreSQL (o compose usava MySQL).";
      forgejoRunner = off "Forgejo Actions runner (act_runner nativo, sem dind)."; # quebrado arrumar depois
      vaultwarden = on "Vaultwarden (módulo NixOS, roda em container gerenciado).";
      searxng = on "SearXNG nativo (uwsgi) + Valkey para o limiter.";

      minepanel = off "MinePanel (backend + frontend) em containers."; # quebrado arrumar depois
      mcRouter = off "mc-router (proxy de Minecraft por hostname)."; # quebrado arrumar depois
      plurrchat = on "PlurrChat (imagem construída fora do Nix).";
      fpDash = on "fp-no-dash (imagem construída fora do Nix).";
      dashdot = on "Dashdot (dashboard de métricas do host).";
      volumeBackup = on "Backup de volumes via offen/docker-volume-backup (Dropbox).";

      # --- desligados: sem dado migrado ainda (ver README)-------------------
      homeAssistant = off "Home Assistant nativo (o container rodava privileged + rede do host).";
      codeServer = off "code-server nativo (falta gerar o hash argon2).";
      seanime = off "Seanime — sem dados em uso no momento.";
      transmission = off "Transmission nativo (par do Seanime).";

      # --- desligados: não estão rodando hoje -------------------------------
      nextcloudAio = off "Nextcloud All-in-One (exige socket do docker).";
      portainer = off "Portainer CE (exige socket do docker).";
      dockhand = off "Dockhand (exige socket do docker).";
      pihole = off ''
        Pi-hole nativo. NÃO habilite junto com o Technitium: os dois querem a
        porta 53 no mesmo host e o systemd não resolve o conflito.
      '';
      minecraft = off "Minecraft via itzg/minecraft-server (o compose atual está vazio).";
    };
  };

  config = {
    selfHost.dataDir = "/var/lib/omega";
    selfHost.secretsDir = "/var/lib/omega/secrets";
    selfHost.acmeEmail = "darkgui@protonmail.com";

    hosts.omega.nixos = {
      # Backend docker para `virtualisation.oci-containers`: mantém o mesmo
      # runtime de hoje, então os containers que montam /var/run/docker.sock
      # (Nextcloud AIO, Portainer, MinePanel) continuam funcionando.
      virtualisation.oci-containers.backend = "docker";

      systemd.tmpfiles.rules = [
        "d ${config.selfHost.dataDir} 0755 root root - -"
        "d ${config.selfHost.secretsDir} 0700 root root - -"
      ];
    };
  };
}

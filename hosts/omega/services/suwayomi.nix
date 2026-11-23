{
  hosts.omega.nixos =
    {
      config,
      lib,
      ...
    }:
    let
      # Fallback seguro: sem `suwayomi/admin_password` em `secrets/omega.yaml` a ativação
      # não quebra e o Traefik restringe a rota à malha `wt0` (ver `traefik.nix`).
      omegaSecretsRaw = builtins.readFile ../../../secrets/omega.yaml;
      hasBasicAuthSecret = builtins.match ".*(^|\n)suwayomi:[[:space:]].*" omegaSecretsRaw != null;

      dataDir = "/var/lib/suwayomi";
    in
    {
      sops = {
        secrets = lib.optionalAttrs hasBasicAuthSecret {
          "suwayomi/admin_password" = { };
        };

        # Lido pelo Podman (root) em tempo de start e injetado como ambiente no container.
        templates = lib.optionalAttrs hasBasicAuthSecret {
          "suwayomi.env".content = ''
            AUTH_MODE=basic_auth
            AUTH_USERNAME=darkgui
            AUTH_PASSWORD=${config.sops.placeholder."suwayomi/admin_password"}
          '';
        };
      };

      # O container roda como UID/GID 1000 (rootful Podman, sem remapeamento de usuário).
      systemd.tmpfiles.rules = [ "d ${dataDir} 0700 1000 1000 -" ];

      # Container oficial: o pacote do nixpkgs está em 2.1.1867 e o canal estável do
      # container já está em 2.4.2373. `pull = "missing"` deixa o `podman-auto-update.timer`
      # (04:00) atualizar a imagem sem puxar cegamente a cada boot.
      virtualisation.quadlet.containers.suwayomi = {
        autoStart = true;
        containerConfig = {
          image = "ghcr.io/suwayomi/suwayomi-server:latest";
          pull = "missing";
          autoUpdate = "registry";
          publishPorts = [ "127.0.0.1:8093:4567" ];
          environments = {
            TZ = "America/Bahia";
            # Obrigatório: o `server.conf` gerado pelo container precisa escutar em
            # 0.0.0.0:4567 para o `PublishPort` do host alcançar o serviço.
            BIND_IP = "0.0.0.0";
            BIND_PORT = "4567";
            DOWNLOAD_AS_CBZ = "true";
          };
          environmentFiles = lib.optional hasBasicAuthSecret config.sops.templates."suwayomi.env".path;
          volumes = [ "${dataDir}:/home/suwayomi/.local/share/Tachidesk" ];
          dropCapabilities = [ "ALL" ];
          noNewPrivileges = true;
        };
      };
    };
}

{
  hosts.omega.nixos =
    {
      config,
      inventory,
      lib,
      pkgs,
      ...
    }:
    let
      omegaSecretsRaw = builtins.readFile ../../../secrets/omega.yaml;
      hasDedicatedSecret = builtins.match ".*(^|\n)pocket_id:[[:space:]].*" omegaSecretsRaw != null;
      generatedKeyPath = "/var/lib/pocket-id/encryption.key";
      keyPath =
        if hasDedicatedSecret then
          config.sops.secrets."pocket_id/encryption_key".path
        else
          generatedKeyPath;
    in
    {
      # Usa `pocket_id/encryption_key` de `secrets/omega.yaml` quando cadastrado; caso contrário,
      # gera e persiste uma chave aleatória de 256 bits no primeiro boot (coberta pelo Restic).
      sops.secrets = lib.optionalAttrs hasDedicatedSecret {
        "pocket_id/encryption_key" = { };
      };

      systemd.services.pocket-id-keygen = lib.mkIf (!hasDedicatedSecret) {
        description = "Generate persistent Pocket ID encryption key on first boot";
        wantedBy = [ "pocket-id.service" ];
        requiredBy = [ "pocket-id.service" ];
        before = [ "pocket-id.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        unitConfig.ConditionPathExists = "!${generatedKeyPath}";
        serviceConfig = {
          Type = "oneshot";
          UMask = "0077";
          ExecStart = pkgs.writeShellScript "pocket-id-keygen" ''
            set -euo pipefail
            install -d -m 0755 -o pocket-id -g pocket-id /var/lib/pocket-id
            ${pkgs.openssl}/bin/openssl rand -base64 32 > "${generatedKeyPath}.tmp"
            chmod 0400 "${generatedKeyPath}.tmp"
            mv "${generatedKeyPath}.tmp" "${generatedKeyPath}"
          '';
        };
      };

      # Provedor OIDC / SSO passwordless (WebAuthn Passkeys) para Forgejo, Miniflux, Karakeep e Immich
      services.pocket-id = {
        enable = true;
        credentials.ENCRYPTION_KEY = keyPath;
        settings = {
          APP_URL = "https://auth.${inventory.domain}";
          HOST = "127.0.0.1";
          PORT = 1411;
          TRUST_PROXY = true;
          ANALYTICS_DISABLED = true;
        };
      };
    };
}

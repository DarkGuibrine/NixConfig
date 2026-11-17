{
  hosts.omega.nixos =
    {
      config,
      inventory,
      lib,
      ...
    }:
    let
      omegaSecretsRaw = builtins.readFile ../../../secrets/omega.yaml;
      hasDedicatedSecret = builtins.match ".*(^|\n)miniflux:[[:space:]].*" omegaSecretsRaw != null;
      adminSecretKey =
        if hasDedicatedSecret then "miniflux/admin_password" else "technitium/admin_password";
    in
    {
      # Usa `miniflux/admin_password` assim que cadastrado em `secrets/omega.yaml` (com fallback seguro)
      sops = {
        secrets = lib.optionalAttrs hasDedicatedSecret {
          "miniflux/admin_password" = { };
        };

        templates."miniflux-admin.env".content = ''
          ADMIN_USERNAME=darkgui
          ADMIN_PASSWORD=${config.sops.placeholder.${adminSecretKey}}
        '';
      };

      services.miniflux = {
        enable = true;
        createDatabaseLocally = true;
        adminCredentialsFile = config.sops.templates."miniflux-admin.env".path;
        config = {
          LISTEN_ADDR = "127.0.0.1:8092";
          BASE_URL = "https://rss.${inventory.domain}/";
          CLEANUP_ARCHIVE_UNREAD_DAYS = "-1";
          CLEANUP_ARCHIVE_READ_DAYS = "60";
        };
      };
    };
}

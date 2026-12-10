{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    { config, ... }:
    {
      # TODO: adicionar `miniflux/admin_password` em `secrets/omega.yaml` via `sops secrets/omega.yaml`
      # e trocar a referência abaixo de `technitium/admin_password` para `miniflux/admin_password`.
      sops.templates."miniflux-admin.env".content = ''
        ADMIN_USERNAME=darkgui
        ADMIN_PASSWORD=${config.sops.placeholder."technitium/admin_password"}
      '';

      services.miniflux = {
        enable = true;
        createDatabaseLocally = true;
        adminCredentialsFile = config.sops.templates."miniflux-admin.env".path;
        config = {
          LISTEN_ADDR = "127.0.0.1:8092";
          BASE_URL = "https://rss.${inventory.domain}/";
          CLEANUP_ARCHIVE_UNREAD_DAYS = "-1";
          CLEANUP_ARCHIVE_READ_DAYS = "60";
          METRICS_COLLECTOR = "1";
          METRICS_ALLOWED_NETWORKS = "127.0.0.1/8";
        };
      };
    };
}

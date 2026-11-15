{
  hosts.omega.nixos =
    {
      config,
      inventory,
      ...
    }:
    {
      # Credenciais iniciais de admin geradas via SOPS (chave já existente em secrets/omega.yaml)
      sops.templates."miniflux-admin.env" = {
        content = ''
          ADMIN_USERNAME=darkgui
          ADMIN_PASSWORD=${config.sops.placeholder."technitium/admin_password"}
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

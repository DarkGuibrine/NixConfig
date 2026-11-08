{
  common.nixos =
    { lib, pkgs, ... }:
    {
      # Locale & Timezone
      time.timeZone = lib.mkDefault "America/Bahia";
      i18n.defaultLocale = lib.mkDefault "pt_BR.UTF-8";

      # Pacotes base do sistema compartilhados por todas as máquinas
      environment = {
        systemPackages = with pkgs; [
          btop
          curl
          dig
          fastfetch
          fd
          git
          htop
          jq
          ncdu
          ookla-speedtest
          ripgrep
          rsync
          unrar
          unzip
          vim
          wget
        ];

        # Variáveis de ambiente padrão
        variables = {
          EDITOR = "vim";
          VISUAL = "vim";
        };
      };

      # Boot & Systemd
      boot.tmp.cleanOnBoot = lib.mkDefault true;
      systemd.oomd.enable = lib.mkDefault true;

      services = {
        timesyncd.enable = lib.mkDefault true;

        # Journald - Limites de armazenamento
        journald.settings.Journal = {
          SystemMaxUse = "500M";
          RuntimeMaxUse = "100M";
        };
      };
    };
}

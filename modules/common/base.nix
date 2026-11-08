let
  common =
    { lib, pkgs, ... }:
    {
      # Locale & Timezone
      time.timeZone = lib.mkDefault "America/Bahia";
      i18n.defaultLocale = lib.mkDefault "pt_BR.UTF-8";

      # Pacotes base do sistema
      environment = {
        systemPackages = with pkgs; [
          curl
          wget
          htop
          vim
          git
          ookla-speedtest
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
in
{
  hosts = {
    Alfa.nixos = common;
    omega.nixos = common;
  };
}

{ ... }:
let
  common =
    { lib, pkgs, ... }:
    {
      # Locale & Timezone
      time.timeZone = lib.mkDefault "America/Bahia";
      i18n.defaultLocale = lib.mkDefault "pt_BR.UTF-8";

      # Pacotes base do sistema
      environment.systemPackages = with pkgs; [
        curl
        wget
        htop
        vim
        git
        ookla-speedtest
      ];

      # Journald - Limites de armazenamento
      services.journald.settings.Journal = {
        SystemMaxUse = "500M";
        RuntimeMaxUse = "100M";
      };

      # Boot & Systemd
      boot.tmp.cleanOnBoot = lib.mkDefault true;
      services.timesyncd.enable = lib.mkDefault true;
      systemd.oomd.enable = lib.mkDefault true;

      # Variáveis de ambiente padrão
      environment.variables = {
        EDITOR = "vim";
        VISUAL = "vim";
      };
    };
in
{
  hosts.Alfa.nixos = common;
  hosts.omega.nixos = common;
}

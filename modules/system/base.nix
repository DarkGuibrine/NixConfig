{
  flake.modules.nixos.base =
    { lib, pkgs, ... }:
    {
      time.timeZone = "America/Bahia";
      i18n.defaultLocale = lib.mkDefault "pt_BR.UTF-8";

      environment = {
        etc."xdg/fastfetch/config.jsonc".source = ./assets/fastfetch.jsonc;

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

        variables = {
          EDITOR = "vim";
          VISUAL = "vim";
        };
      };

      boot.tmp.cleanOnBoot = lib.mkDefault true;
      systemd.oomd.enable = lib.mkDefault true;

      services = {
        timesyncd.enable = lib.mkDefault true;

        journald.settings.Journal = {
          SystemMaxUse = "500M";
          RuntimeMaxUse = "100M";
        };
      };
    };
}

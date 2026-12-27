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
          wget
        ];

        variables = {
          # O módulo base do NixOS define `vim`; aqui o editor padrão é o `nano`.
          EDITOR = lib.mkForce "nano";
          VISUAL = lib.mkForce "nano";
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

  flake.modules.homeManager.base =
    { lib, ... }:
    {
      home = {
        stateVersion = lib.mkDefault "25.11";
        fileOverlapResolution = lib.mkDefault "override";
        backupFileExtension = lib.mkDefault "bak";
      };
    };
}

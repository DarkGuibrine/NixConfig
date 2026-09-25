{ ... }:
let
  common =
    { lib, pkgs, ... }:
    {
      time.timeZone = lib.mkDefault "America/Bahia";
      i18n.defaultLocale = lib.mkDefault "pt_BR.UTF-8";

      environment.systemPackages = with pkgs; [
        curl
        wget
        htop
        vim
        git
        ookla-speedtest
        mcp-nixos
      ];
      programs.git.enable = true;

      services.journald.settings.Journal = {
        SystemMaxUse = "500M";
        RuntimeMaxUse = "100M";
      };
      boot.tmp.cleanOnBoot = lib.mkDefault true;

      services.timesyncd.enable = lib.mkDefault true;

      systemd.oomd.enable = lib.mkDefault true;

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

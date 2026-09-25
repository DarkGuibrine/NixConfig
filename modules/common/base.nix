# Base mínima do sistema: locale, ferramentas, limites de log e relógio.
# mkDefault aqui permite que cada host sobrescreva sem mkForce.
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

  # Relógio sempre certo (importante p/ TLS, WireGuard/NetBird, builds).
  services.timesyncd.enable = lib.mkDefault true;

  # Mata o processo culpado em vez de travar a máquina em OOM.
  systemd.oomd.enable = lib.mkDefault true;

  environment.variables = {
    EDITOR = "vim";
    VISUAL = "vim";
  };
}

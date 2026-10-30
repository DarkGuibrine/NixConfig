{ ... }:
{
  hosts.Alfa.nixos = {
    # NetworkManager & Wake-on-LAN
    networking = {
      networkmanager.enable = true;
      interfaces.enp12s0.wakeOnLan.enable = true;
    };

    # Locale Settings (PT-BR)
    i18n = {
      extraLocaleSettings = {
        LC_ADDRESS = "pt_BR.UTF-8";
        LC_IDENTIFICATION = "pt_BR.UTF-8";
        LC_MEASUREMENT = "pt_BR.UTF-8";
        LC_MONETARY = "pt_BR.UTF-8";
        LC_NAME = "pt_BR.UTF-8";
        LC_NUMERIC = "pt_BR.UTF-8";
        LC_PAPER = "pt_BR.UTF-8";
        LC_TELEPHONE = "pt_BR.UTF-8";
        LC_TIME = "pt_BR.UTF-8";
      };
    };

    # Keyboard Layout
    services.xserver.xkb = {
      layout = "us";
      variant = "intl";
    };
    console.keyMap = "us";

    # Fish Aliases (host-specific)
    programs.fish.shellAliases = {
      gitupdate = "git add -A && git commit -m";
    };
  };
}

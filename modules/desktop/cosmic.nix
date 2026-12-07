_: {
  flake.modules.nixos.desktop-cosmic =
    { config, pkgs, ... }:
    {
      services = {
        displayManager.cosmic-greeter.enable = true;
        desktopManager.cosmic = {
          enable = true;
          xwayland.enable = true;
          showExcludedPkgsWarning = false;
        };
        # Evita conflito de nice/classes com o escalonador BPF scx_lavd quando scx-loader está ativo
        system76-scheduler.enable = !config.services.scx-loader.enable;
      };

      environment.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = 1;

      programs.kdeconnect.enable = true;

      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-cosmic ];
        config.common.default = "*";
      };
    };
  flake.modules.homeManager.desktop-cosmic = {
    home.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = "1";
  };
}

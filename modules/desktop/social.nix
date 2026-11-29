# Esqueleto da feature `home.desktop-social`: pacotes de mensageria/e-mail,
# configuração base do Nixcord/Equibop, `extraConfig` e o `force` dos
# `settings.json`. A lista de plugins vive em `./social/plugins.nix`.
{
  home.desktop-social =
    {
      config,
      inputs,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.nixcord.homeModules.nixcord ];

      home.packages = with pkgs; [
        protonmail-desktop
        telegram-desktop
        thunderbird
      ];

      programs.nixcord = {
        enable = true;
        discord.enable = false;
        vesktop.enable = false;
        equibop = {
          enable = true;
          settings = {
            discordBranch = "stable";
            minimizeToTray = true;
            arRPC = true;
            splashColor = "rgb(243, 243, 244)";
            splashBackground = "rgb(44, 45, 50)";
            middleClickAutoscroll = false;
            spellCheckLanguages = [
              "pt-BR"
              "pt"
            ];
          };
        };

        config = {
          # Desligado de propósito: com Nix o binário é selado no build, e o
          # autoUpdate do Nixcord busca do git, quebrando reprodutibilidade e cache.
          autoUpdate = false;
          autoUpdateNotification = true;
          useQuickCss = true;

          themes = { };
        };

        extraConfig = {
          plugins = {
            betterCommands.allowNewlinesInCommands = true;
            commandsAPI.enable = true;
            headerBarAPI.enable = true;
            messageAccessoriesAPI.enable = true;
            messageEventsAPI.enable = true;
            messageLoggerEnhanced.showLogsButton = true;
            messageUpdaterAPI.enable = true;
            userAreaAPI.enable = true;
            userSettingsAPI.enable = true;
          };
          notifications = {
            timeout = 5000;
            position = "bottom-right";
            useNative = "not-focused";
            missed = true;
            logLimit = 50;
          };
          cloud = {
            authenticated = true;
            url = "https://cloud.equicord.org/";
            settingsSync = false;
            settingsSyncVersion = 1790187926174;
          };
        };
      };

      # O Equibop reescreve `settings.json` em runtime; o backup `*.bak` do
      # Home Manager falha quando o `.bak` anterior já existe e derruba o
      # `home-manager-gui.service`. `force` sobrescreve sem tentar backup.
      home.file = {
        "${config.home.homeDirectory}/.config/equibop/settings.json".force = true;
        "${config.home.homeDirectory}/.config/equibop/settings/settings.json".force = true;
      };
    };
}

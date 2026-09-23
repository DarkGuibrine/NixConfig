# Equibop via nixcord — plugins e configs portados do settings.json anterior
# (~/.config/equibop/settings/settings.json).
#
# IMPORTANTE: com nixcord, edições feitas no menu Plugins do app NÃO
# persistem — mude aqui e rebuild.
{ inputs, ... }:
{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  programs.nixcord = {
    enable = true;
    # Só Equibop — discord/vesktop desligados para não instalar clientes extras.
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
      autoUpdate = true;
      autoUpdateNotification = true;
      useQuickCss = true;

      # Temas instalados mas DESLIGADOS (como antes).
      # enabledThemes NÃO é declarado aqui: o Stylix o gerencia (stylix.theme.css).
      themes = {
        "discord-system24.css" = ./equibop-themes/discord-system24.css;
        "noctalia-material.theme.css" = ./equibop-themes/noctalia-material.theme.css;
        "noctalia.theme.css" = ./equibop-themes/noctalia.theme.css;
      };

      plugins = {
        # --- Portados do settings.json anterior (33) ---
        accountPanelServerProfile.enable = true;
        advancedPermissions.enable = true;
        betterCommands.enable = true;
        betterSessions.enable = true;
        betterSettings.enable = true;
        callTimer.enable = true;
        concatenatedComponentExtractor.enable = true;
        crashHandler.enable = true;
        disableDeepLinks.enable = true;
        equicordHelper.enable = true;
        fakeNitro.enable = true;
        fixFileExtensions.enable = true;
        fixImagesQuality.enable = true;
        forceOwnerCrown.enable = true;
        gameActivityToggle.enable = true;
        messageClickActions.enable = true;
        messageLogger.enable = true;
        messageLogger.ignoreBots = false;
        messageLoggerEnhanced.enable = true;
        messageLoggerEnhanced.imageCacheDir = "/home/gui/.config/equibop/MessageLoggerData/savedImages";
        messageLoggerEnhanced.logsDir = "/home/gui/.config/equibop/MessageLoggerData";
        noTrack.enable = true;
        settings.enable = true;
        showHiddenChannels.enable = true;
        showHiddenThings.enable = true;
        supportHelper.enable = true;
        webContextMenus.enable = true;
        webKeybinds.enable = true;
        webKeybinds.overrideCommonKeybinds = true;
        webScreenShareFixes.enable = true;

        # --- Privacidade ---
        invisibleChat.enable = true; # ler sem mandar "visto"
        silentTyping.enable = true; # esconder "digitando..."
        clearUrls.enable = true; # tira tracking (?utm_ etc.) dos links

        # --- Voz ---
        volumeBooster.enable = true; # volume até 200%
        voiceMessages.enable = true; # mandar mensagem de voz
        voiceDownload.enable = true; # baixar áudios/mensagens de voz

        # --- Leitura/organização ---
        imageZoom.enable = true; # zoom em imagens com scroll
        pinDms.enable = true; # fixar e agrupar DMs
        betterFolders.enable = true; # pastas de servidores melhoradas
        messageLinkEmbeds.enable = true; # preview de links de mensagem
        fixYoutubeEmbeds.enable = true; # embeds de YouTube melhores
        reverseImageSearch.enable = true; # busca reversa por botão direito
        whoReacted.enable = true; # ver quem reagiu
        readAllNotificationsButton.enable = true; # "marcar tudo como lido"
        quickReply.enable = true; # responder com atalho
        validReply.enable = true; # pular pra mensagem respondida
        characterCounter.enable = true; # contador de caracteres
        noReplyMention.enable = true; # responder sem pingar por padrão

        # --- Info de servidor/usuário ---
        platformIndicators.enable = true; # ícone de celular/console/etc.
        roleColorEverywhere.enable = true; # cor de cargo na lista/chat/voz
        memberCount.enable = true; # contador de membros
        serverInfo.enable = true; # info do servidor no botão direito
        showConnections.enable = true; # contas conectadas no perfil
        relationshipNotifier.enable = true; # avisa add/remove de amigos
        reviewDb.enable = true; # ver reviews de usuários
        usrbg.enable = true; # ver banners custom de outros usuários

        # --- Dev ---
        shikiCodeblocks.enable = true; # highlight de código melhor
        viewRaw.enable = true; # ver conteúdo cru da mensagem
        experiments.enable = true; # aba de experimentos do Discord
        noDevtoolsWarning.enable = true; # sem aviso ao abrir devtools

        # --- Declutter/performance ---
        noNitroUpsell.enable = true; # esconde propagandas do Nitro
        hideChatButtons.enable = true; # esconde botões nitro (gift/gif)
        youtubeAdblock.enable = true; # sem anúncio em embed de YouTube
        pauseInvitesForever.enable = true; # convites parados (menos animação)

        # --- Tradução (recebidas -> pt) ---
        translate.enable = true;
        translate.receivedOutput = "pt";

        # --- Descoberta ---
        newPluginsManager.enable = true; # avisa sobre plugins novos
      };
    };

    # Bits sem opção tipada no nixcord (vão crus pro settings.json).
    # Chaves de plugin em camelCase igual acima — o nixcord converte
    # sozinho (betterCommands -> BetterCommands, enable -> enabled,
    # showLogsButton -> ShowLogsButton). Manter o MESMO case do bloco
    # `config` é obrigatório: o merge acontece antes da conversão e
    # cases diferentes virariam chaves duplicadas com perda de dados.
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
        settingsSync = true;
        settingsSyncVersion = 1790187926174;
      };
    };
  };

  # autoEnable já ligaria, explícito documenta a intenção.
  stylix.targets.nixcord.enable = true;
}

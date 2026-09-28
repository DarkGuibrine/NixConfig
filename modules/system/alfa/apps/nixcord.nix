{ ... }:
{
  flake-file.inputs = {
    nixcord.url = "github:4evy/nixcord";
    nixcord.inputs.nixpkgs.follows = "nixpkgs";
    nixcord.inputs.nixpkgs-nixcord.follows = "nixpkgs";
  };

  hosts.Alfa.home =
    {
      config,
      inputs,
      ...
    }:
    {
      imports = [ inputs.nixcord.homeModules.nixcord ];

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
          # autoUpdate do Nixcord busca do git, quebrando reprodutibilidade e
          # o cache. Atualize bumping a versão no flake.
          autoUpdate = false;
          autoUpdateNotification = true;
          useQuickCss = true;

          themes = { };

          plugins = {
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
            messageLoggerEnhanced.imageCacheDir = "${config.home.homeDirectory}/.config/equibop/MessageLoggerData/savedImages";
            messageLoggerEnhanced.logsDir = "${config.home.homeDirectory}/.config/equibop/MessageLoggerData";
            noTrack.enable = true;
            settings.enable = true;
            showHiddenChannels.enable = true;
            showHiddenThings.enable = true;
            supportHelper.enable = true;
            webContextMenus.enable = true;
            webKeybinds.enable = true;
            webKeybinds.overrideCommonKeybinds = true;
            webScreenShareFixes.enable = true;

            invisibleChat.enable = true;
            silentTyping.enable = true;
            clearUrls.enable = true;

            volumeBooster.enable = true;
            voiceMessages.enable = true;
            voiceDownload.enable = true;

            imageZoom.enable = true;
            pinDms.enable = true;
            betterFolders.enable = false;
            messageLinkEmbeds.enable = true;
            fixYoutubeEmbeds.enable = true;
            reverseImageSearch.enable = true;
            whoReacted.enable = true;
            readAllNotificationsButton.enable = true;
            quickReply.enable = true;
            validReply.enable = true;
            characterCounter.enable = true;
            noReplyMention.enable = true;

            platformIndicators.enable = true;
            roleColorEverywhere.enable = true;
            memberCount.enable = true;
            serverInfo.enable = true;
            showConnections.enable = true;
            relationshipNotifier.enable = true;
            reviewDb.enable = true;
            usrbg.enable = true;

            shikiCodeblocks.enable = true;
            viewRaw.enable = true;
            experiments.enable = true;
            noDevtoolsWarning.enable = true;

            noNitroUpsell.enable = true;
            hideChatButtons.enable = true;
            youtubeAdblock.enable = true;
            pauseInvitesForever.enable = true;

            translate.enable = true;
            translate.receivedOutput = "pt";

            newPluginsManager.enable = true;
          };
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
            settingsSync = true;
            settingsSyncVersion = 1790187926174;
          };
        };
      };
    };
}

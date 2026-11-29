# Lista de plugins do Equibop/Nixcord (configuração `config.plugins`) com os
# fixers de embed via `textReplace.regexRules`.
{
  home.desktop-social =
    { config, ... }:
    {
      programs.nixcord.config.plugins = {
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
        fakeNitro.enable = false; # ate durar o nitro
        fixFileExtensions.enable = true;
        fixImagesQuality.enable = true;
        forceOwnerCrown.enable = true;
        gameActivityToggle.enable = true;
        messageClickActions.enable = true;
        messageLogger.enable = false;
        messageLoggerEnhanced = {
          enable = true;
          imageCacheDir = "${config.home.homeDirectory}/.config/equibop/MessageLoggerData/savedImages";
          logsDir = "${config.home.homeDirectory}/.config/equibop/MessageLoggerData";
        };
        noTrack.enable = true;
        settings.enable = true;
        showHiddenChannels.enable = true;
        showHiddenThings.enable = true;
        supportHelper.enable = true;
        webContextMenus.enable = true;
        webKeybinds = {
          enable = true;
          overrideCommonKeybinds = true;
        };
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

        translate = {
          enable = true;
          receivedOutput = "pt";
        };

        newPluginsManager.enable = true;

        # --- Embeds & Fixers de Links ---
        fixSpotifyEmbeds = {
          enable = true;
          volume = 10.0; # Evita volume estourado em 100%
        };
        unsuppressEmbeds.enable = true;
        showMessageEmbeds.enable = true;

        # Substituição automática de links para gerar embeds ricos e com preview
        textReplace = {
          enable = true;
          regexRules = [
            {
              name = "Instagram Embed Fixer";
              find = "/https?:\\/\\/(?:www\\.)?instagram\\.com\\/([^\\s]+)/g";
              replace = "https://www.oginstagram.com/$1";
              onlyIfIncludes = "instagram.com";
              scope = "myMessages";
            }
            {
              name = "Twitter / X Embed Fixer";
              find = "/https?:\\/\\/(?:www\\.)?(?:twitter\\.com|x\\.com)\\/([^\\s]+)/g";
              replace = "https://fixupx.com/$1";
              onlyIfIncludes = "";
              scope = "myMessages";
            }
            {
              name = "TikTok Embed Fixer";
              find = "/https?:\\/\\/(?:www\\.)?(?:tiktok\\.com|vm\\.tiktok\\.com)\\/([^\\s]+)/g";
              replace = "https://www.tnktok.com/$1";
              onlyIfIncludes = "tiktok.com";
              scope = "myMessages";
            }
            {
              name = "Reddit Embed Fixer";
              find = "/https?:\\/\\/(?:www\\.)?reddit\\.com\\/([^\\s]+)/g";
              replace = "https://rxddit.com/$1";
              onlyIfIncludes = "reddit.com";
              scope = "myMessages";
            }
          ];
        };

        # --- QoL & Usabilidade Adicionais ---
        userpluginInstaller.enable = true;
        copyUserUrls.enable = true;
        mentionAvatars.enable = false; # Desativado: causa crash ao marcar usuários após updates recentes do Discord
        mutualGroupDms.enable = true;
        openInApp.enable = true;
        imageLink.enable = true;
        serverListIndicators.enable = true;
      };
    };
}

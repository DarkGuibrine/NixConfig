# Lista de plugins do Equicord no Discord Phoenix (`config.plugins.equicordPhoenix`)
# com os fixers de embed via `textReplace.regexRules`.
{
  flake.modules.homeManager.desktop-social = _: {
    programs.nixcord.config.plugins.equicordPhoenix = {
      accountPanelServerProfile.enable = true;
      advancedPermissions.enable = true;
      betterCommands.enable = true;
      betterSessions.enable = true;
      betterSettings.enable = true;
      callTimer.enable = true;
      crashHandler.enable = true;
      equicordHelper.enable = true;
      fixFileExtensions.enable = true;
      fixImagesQuality.enable = true;
      forceOwnerCrown.enable = true;
      gameActivityToggle.enable = true;
      messageClickActions.enable = true;
      messageLogger.enable = false;
      messageLoggerEnhanced = {
        enable = true;
        showLogsButton = true;
      };
      noTrack.enable = true;
      settings.enable = true;
      showHiddenChannels.enable = true;
      showHiddenThings.enable = true;

      invisibleChat.enable = true;
      silentTyping.enable = true;
      clearUrls.enable = true;

      volumeBooster.enable = true;
      voiceMessages.enable = true;
      voiceDownload.enable = true;

      imageZoom.enable = true;
      pinDms.enable = true;
      messageLinkEmbeds.enable = true;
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
      pauseInvitesForever.enable = true;

      translate = {
        enable = true;
        receivedOutput = "pt";
      };

      newPluginsManager.enable = true;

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

      copyUserUrls.enable = true;
      mentionAvatars.enable = false; # Desativado: causa crash ao marcar usuários após updates recentes do Discord
      mutualGroupDms.enable = true;
      openInApp.enable = true;
      imageLink.enable = true;
      serverListIndicators.enable = true;

      openInMpv.enable = true;
      messageTranslate = {
        enable = true;
        targetLanguage = "pt";
        excludedLanguages = "pt";
      };
      scheduledMessages.enable = true;
      markdownTables.enable = true;
      unindent.enable = true;
      copyFileContents.enable = true;
      noBlockedMessages.enable = true;
      blockKeywords.enable = true;
      autoDndWhilePlaying.enable = true;
      noMiddleClickPaste.enable = true;
      noF1.enable = true;

      commandPalette.enable = true;
      channelTabs.enable = true;
      recentDmSwitcher.enable = true;
      frequentQuickSwitcher.enable = true;
      serverSearch.enable = true;
      sidebarChat.enable = true;
      messageLinkTooltip.enable = true;
      imageFilename.enable = true;
      downloadAllAttachments.enable = true;
      directFileDownload.enable = true;
      zipPreview.enable = true;
      pictureInPicture.enable = true;
      mediaPlaybackSpeed.enable = true;

      voiceMessageTranscriber.enable = true;
      voiceMessagesInBackground.enable = true;
      voiceRejoin.enable = true;
      disableCallIdle.enable = true;
      voiceJoinMessages.enable = true;
      streamerModeOn.enable = true;

      ignoreCalls.enable = true;
      silenceUsers.enable = true;
      noOnboardingDelay.enable = true;
      noPendingCount.enable = true;
      declutter.enable = true;
      hideServers.enable = true;
      noProfileThemes.enable = true;
      noSystemBadge.enable = true;
    };
  };
}

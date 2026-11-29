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

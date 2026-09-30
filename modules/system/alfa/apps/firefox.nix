{
  config,
  lib,
  ...
}:
let
  inherit (lib) concatStringsSep mkIf;

  # `desktop` é opção do flake-parts, não do Home Manager.
  desktop = config.desktop;

  amo = short: "https://addons.mozilla.org/firefox/downloads/latest/${short}/latest.xpi";

  ublockExtraLists = [
    "https://filters.adtidy.org/extension/ublock/filters/3.txt"
    "https://raw.githubusercontent.com/DandelionSprout/adfilt/master/LegitimateURLShortener.txt"
    "https://raw.githubusercontent.com/StevenBlack/hosts/master/alternates/fakenews-gambling-porn/hosts"
  ];
in
{
  hosts.Alfa.home =
    {
      config,
      pkgs,
      ...
    }:
    {
      programs.firefox = {
        enable = true;
        package = pkgs.firefox;

        languagePacks = [
          "pt-BR"
          "en-US"
        ];

        # pkcs11Modules = [ pkgs.opensc ];

        policies = {
          DontCheckDefaultBrowser = true;
          DisableFormHistory = true;
          DisableMasterPasswordCreation = true;
          DisableScreenshots = true;
          DisablePocket = true;
          DisableTelemetry = true;
          DisableFirefoxStudies = true;
          DisableProfileImport = true;
          DisableProfileRefresh = true;
          DisableForgetButton = true;
          DisableSetDesktopBackground = true;
          DisplayMenuBar = "never";
          DisplayOnMenu = 0;
          PasswordManagerEnabled = true;

          # Sem DisableFirefoxAccounts: é o que bloqueia o login e o Sync.
          ExtensionSettings = {
            "*".installation_mode = "normal_installed";

            "uBlock0@raymondhill.net" = {
              install_url = amo "ublock-origin";
              installation_mode = "force_installed";
              updates_disabled = true;
            };

            # GUID extraído do manifest.json do .xpi.
            "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
              install_url = amo "bitwarden-password-manager";
              installation_mode = "force_installed";
              updates_disabled = true;
            };

            "@testpilot-containers" = {
              install_url = amo "multi-account-containers";
              installation_mode = "force_installed";
              updates_disabled = true;
            };

            "addon@darkreader.org" = {
              install_url = amo "darkreader";
              installation_mode = "force_installed";
              updates_disabled = true;
            };

            "{7a7a4a92-a2a0-41d1-9fd7-1e92480d612d}" = {
              install_url = amo "stylus";
              installation_mode = "force_installed";
              updates_disabled = true;
            };
          };

          "3rdparty" = {
            Extensions."uBlock0@raymondhill.net".adminSettings = {
              userSettings = {
                uiTheme = "dark";
                uiAccentCustom = true;
                uiAccentCustom0 = "#7aa2f7";
                cloudStorageEnabled = false;
                externalLists = concatStringsSep "\n" ublockExtraLists;
              };

              selectedFilterLists = [
                "CZE-0"
                "adguard-generic"
                "adguard-annoyance"
                "adguard-social"
                "adguard-spyware-url"
                "easylist"
                "easyprivacy"
                "ublock-abuse"
                "ublock-badware"
                "ublock-filters"
                "ublock-privacy"
                "ublock-quick-fixes"
                "ublock-unbreak"
                "urlhaus-1"
              ];
            };
          };
        };

        nativeMessagingHosts = mkIf (desktop == "kde") [
          pkgs.kdePackages.plasma-browser-integration
        ];

        enableGnomeExtensions = desktop == "gnome";

        profiles.default = {
          name = "default";
          isDefault = true;
          path = "default";

          settings = {
            "browser.startup.homepage" = "about:blank";
            "browser.startup.page" = 0;
            "browser.sessionstore.resume_from_crash" = true;
            "browser.tabs.warnOnClose" = true;
            "browser.tabs.warnOnCloseOtherTabs" = true;
            "browser.tabs.closeWindowWithLastTab" = false;
            "browser.aboutwelcome.enabled" = false;
            "browser.newtabpage.activity-stream.feeds.topsites" = false;
            "browser.newtabpage.activity-stream.feeds.telemetry" = false;
            "browser.newtabpage.activity-stream.feeds.snippets" = false;
            "browser.newtabpage.activity-stream.showSponsored" = false;
            "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
            "browser.newtabpage.showSponsoredTopSites" = false;
            "browser.newtabpage.discovery.stream" = false;
            "browser.newtabpage.discovery.topsites" = false;
            "browser.shell.checkDefaultBrowser" = false;
            "browser.messaging-system.whatsNewPanel.enabled" = false;
            "browser.uitour.enabled" = false;
            "datareporting.healthreport.uploadEnabled" = false;
            "datareporting.policy.dataSubmissionEnabled" = false;
            "toolkit.telemetry.enabled" = false;
            "toolkit.telemetry.unified" = false;
            "toolkit.telemetry.archive.enabled" = false;
            "app.shield.optoutstudiesEnabled" = false;

            # Login Mozilla + Sync.
            "identity.fxaccounts.enabled" = true;
            "identity.fxaccounts.autoconfig.uri" = "https://accounts.firefox.com";
            "services.sync.engine.addons" = true;
            "services.sync.engine.bookmarks" = true;
            "services.sync.engine.history" = true;
            "services.sync.engine.passwords" = true;
            "services.sync.engine.prefs" = true;
            "services.sync.engine.tabs" = true;
            "services.sync.engine.urlbar" = true;
            "services.sync.engine.formhistory" = true;
            "services.sync.engine.extsettings" = true;

            "signon.rememberSignons" = true;
            "signon.autofillForms" = true;
            "signon.generation.enabled" = true;

            # Barra lateral com abas verticais.
            "sidebar.revamp" = true;
            "sidebar.verticalTabs" = true;
            "sidebar.position_start" = true;
            "sidebar.visibility" = "always-show";

            "intl.locale.requested" = "pt-BR";
            "browser.search.region" = "BR";
            "browser.search.isUS" = false;
            "distribution.searchplugins.defaultLocale" = "pt-BR";
            "general.useragent.locale" = "pt-BR";
            "accept_languages" = "pt-BR,pt,en-US,en";

            "privacy.trackingprotection.enabled" = true;
            "privacy.trackingprotection.pbmode.enabled" = true;
            "privacy.trackingprotection.socialtracking.enabled" = true;
            "privacy.trackingprotection.cryptomining.enabled" = true;
            "privacy.trackingprotection.fingerprinting.enabled" = true;
            "privacy.donottrackheader.enabled" = true;
            "privacy.resistFingerprinting" = true;
            "privacy.resistFingerprinting.pbmode" = true;
            "privacy.firstparty.isolate" = true;
            "privacy.partition.network_state" = true;
            "privacy.clearOnShutdown.history" = true;
            "privacy.clearOnShutdown.downloads" = true;
            "privacy.clearOnShutdown.formdata" = true;
            "privacy.clearOnShutdown.sessions" = true;
            "privacy.sanitize.sanitizeOnShutdown" = true;
            "network.cookie.cookieBehavior" = 5;
            "network.http.referer.XOriginPolicy" = 0;
            "network.http.referer.XOriginTrimmingPolicy" = 2;
            "network.http.referer.defaultPolicy" = 2;
            "network.proxy.allow_hijacking_localhost" = false;

            "network.prefetch-next" = true;
            "network.predictor.enabled" = true;
            "network.dns.disablePrefetch" = false;
            "network.http.speculative-parallel-limit" = 0;
            "network.http.max-pipelining-requests" = 0;
            "network.http.http-pipelining" = false;
            "network.http.keep-alive-timeout" = 300;

            "browser.download.useDownloadDir" = true;
            "browser.download.folderList" = 2;
            "browser.download.dir" = "${config.home.homeDirectory}/Downloads";
            "browser.download.always_ask_before_handling_new_types" = false;
            "browser.helperApps.neverAsk.saveToDisk" = "application/octet-stream,application/pdf";
            "browser.download.start_downloads_in_tmp_dir" = false;
            "browser.download.manager.addToRecentDocs" = false;

            "pdfjs.enabled" = true;
            "pdfjs.enableScripting" = false;
            "pdfjs.enableScriptingForms" = false;
            "pdfjs.disableFontFace" = false;

            "media.autoplay.default" = 5;
            "media.autoplay.blocking_policy" = 2;
            "media.autoplay.block-webaudio" = true;
            "media.block-autoplay-until-in-foreground" = true;
            "media.peerconnection.enabled" = true;
            "media.peerconnection.ice.default_address_only" = true;
            "media.peerconnection.ice.no_host" = true;
            "media.peerconnection.ice.proxy_only_if_behind_proxy" = true;
            "media.getusermedia.audiocapture.enabled" = true;
            "dom.webaudio.enabled" = true;

            "widget.use-xdg-desktop-portal.file-picker" = 1;
            "widget.gtk4.filechooser" = true;
            "dom.w3c_touch_events.enabled" = 1;
            "ui.prefersReducedMotion" = 0;
            "layout.css.prefers-color-scheme.content-override" = 0;
            "layout.css.prefers-color-scheme.content-override.mac" = 0;

            "browser.compactmode.show" = true;
            "browser.uidensity" = 1;
            "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
            "svg.context-properties.content.enabled" = true;
            "devtools.console.stdout.content" = true;
            "browser.tabs.inTitlebar" = 0;
            "browser.bookmarks.defaultLocation" = "toolbar";
            "browser.toolbar.countTabs" = false;
            "browser.urlbar.suggest.quickactions" = false;
            "browser.urlbar.trimURLs" = false;
            "browser.urlbar.topsites.enabled" = false;

            "privacy.userContext.enabled" = true;
            "privacy.userContext.ui.enabled" = true;
            "privacy.userContext.longPressBehavior" = 2;
          };

          extraConfig = "";

          search = {
            force = true;
            default = "searxng";
            privateDefault = "searxng";
            order = [
              "searxng"
              "ddg"
              "google"
              "wikipedia-pt"
              "youtube"
              "github"
              "nixpkgs"
              "nixos-options"
              "nixos-wiki"
            ];

            engines = {
              searxng = {
                name = "SearXNG";
                urls = [
                  {
                    template = "https://searxng.darkgui.com.br/search";
                    params = [
                      {
                        name = "q";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "https://searxng.darkgui.com.br/static/themes/simple/img/favicon.png";
                definedAliases = [ "@sx" ];
              };

              ddg.metaData.alias = "@ddg";
              google.metaData.hidden = true;
              wikipedia-pt.metaData.alias = "@wp";

              github = {
                name = "GitHub";
                urls = [
                  {
                    template = "https://github.com/search";
                    params = [
                      {
                        name = "q";
                        value = "{searchTerms}";
                      }
                      {
                        name = "type";
                        value = "repositories";
                      }
                    ];
                  }
                ];
                icon = "https://github.githubassets.com/favicons/favicon.svg";
                definedAliases = [ "@gh" ];
              };

              nixpkgs = {
                name = "Nix Packages";
                urls = [
                  {
                    template = "https://search.nixos.org/packages";
                    params = [
                      {
                        name = "channel";
                        value = "unstable";
                      }
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@np" ];
              };

              nixos-options = {
                name = "NixOS Options";
                urls = [
                  {
                    template = "https://search.nixos.org/options";
                    params = [
                      {
                        name = "channel";
                        value = "unstable";
                      }
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@no" ];
              };

              nixos-wiki = {
                name = "NixOS Wiki";
                urls = [
                  {
                    template = "https://wiki.nixos.org/w/index.php";
                    params = [
                      {
                        name = "search";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@nw" ];
              };
            };
          };

          containersForce = true;
          containers = {
            work = {
              name = "Trabalho";
              color = "blue";
              icon = "briefcase";
              id = 1;
            };
            personal = {
              name = "Pessoal";
              color = "turquoise";
              icon = "fingerprint";
              id = 2;
            };
            banking = {
              name = "Banco";
              color = "green";
              icon = "dollar";
              id = 3;
            };
            shopping = {
              name = "Compras";
              color = "orange";
              icon = "cart";
              id = 4;
            };
          };

          # Necessário para o Stylix injetar o tema do Firefox Color.
          extensions.force = true;

          bookmarks = {
            enable = true;
            force = true;
            settings = [
              {
                name = "Nix";
                toolbar = true;
                bookmarks = [
                  {
                    name = "NixOS";
                    url = "https://nixos.org";
                  }
                  {
                    name = "NixOS Wiki";
                    url = "https://wiki.nixos.org";
                  }
                  {
                    name = "Search NixOS";
                    url = "https://search.nixos.org";
                  }
                  {
                    name = "Nixhub";
                    url = "https://nixhub.dev";
                  }
                  {
                    name = "NixOS Discourse";
                    url = "https://discourse.nixos.org";
                  }
                ];
              }
              {
                name = "Dev";
                toolbar = false;
                bookmarks = [
                  {
                    name = "GitHub";
                    url = "https://github.com";
                  }
                  {
                    name = "GitLab";
                    url = "https://gitlab.com";
                  }
                  {
                    name = "Codeberg";
                    url = "https://codeberg.org";
                  }
                  {
                    name = "MDN";
                    url = "https://developer.mozilla.org";
                  }
                  {
                    name = "MozillaZine";
                    url = "https://wiki.mozilla.org";
                  }
                ];
              }
              {
                name = "Daily";
                toolbar = false;
                bookmarks = [
                  {
                    name = "Hacker News";
                    url = "https://news.ycombinator.com";
                  }
                  {
                    name = "Lobsters";
                    url = "https://lobste.rs";
                  }
                  {
                    name = "Reddit";
                    url = "https://reddit.com";
                  }
                ];
              }
            ];
          };

          handlers = {
            force = true;

            schemes = {
              mailto = {
                action = 2;
                ask = false;
                handlers = [
                  {
                    name = "Thunderbird";
                    uriTemplate = "thunderbird";
                  }
                ];
              };

              magnet = {
                action = 2;
                ask = false;
                handlers = [
                  {
                    name = "Transmission";
                    uriTemplate = "transmission";
                  }
                ];
              };

              irc = {
                action = 2;
                ask = false;
                handlers = [
                  {
                    name = "HexChat";
                    uriTemplate = "hexchat";
                  }
                ];
              };

              news = {
                action = 2;
                ask = false;
                handlers = [
                  {
                    name = "Thunderbird";
                    uriTemplate = "thunderbird";
                  }
                ];
              };
            };

            mimeTypes = {
              "application/pdf" = {
                action = 3;
                ask = false;
                extensions = [ "pdf" ];
              };

              "application/octet-stream" = {
                action = 0;
                ask = false;
              };
            };
          };

          userContent = ''
            #firefox-color-banner { display: none !important; }
          '';
        };
      };

      stylix.targets.firefox = {
        enable = true;
        profileNames = [ "default" ];
        colorTheme.enable = true;
        firefoxGnomeTheme.enable = true;
      };
    };
}

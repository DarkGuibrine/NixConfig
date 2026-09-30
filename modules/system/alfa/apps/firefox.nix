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

  # Firefox lê $XREAppDist/policies.json na raiz. /etc não serve (MOZ_SYSTEM_DIR
  # aponta pro store) e programs.firefox.policies aninha sob "policies".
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
    # Gerenciador integrado desligado; o Bitwarden assume.
    PasswordManagerEnabled = false;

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
in
{
  hosts.Alfa.home =
    {
      config,
      pkgs,
      ...
    }:
    let
      # Empacota um .xpi do AMO como pacote Nix. O Home Manager exige o
      # atributo `addonId` no passthru para instalar em globalExtensions.
      addon =
        {
          short,
          extid,
          sha256,
          addonId ? extid,
        }:
        pkgs.runCommand "firefox-addon-${short}"
          {
            nativeBuildInputs = [
              pkgs.unzip
              pkgs.zip
            ];
          }
          ''
            # O Home Manager referencia o xpi por
            # share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}/,
            # um GUID fixo definido em mkFirefoxModule.nix (extensionPath).
            dir="$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}"
            mkdir -p "$dir"
            unzip -q ${
              pkgs.fetchurl {
                inherit sha256;
                url = amo short;
              }
            } -d unpacked
            # O AMO entrega o .xpi ja descompactado (manifest.json na raiz);
            # o Home Manager espera um zip, entao remontamos.
            cd unpacked
            zip -q -r -0 "$dir/${extid}.xpi" .
          ''
        // {
          inherit addonId;
          passthru.addonId = extid;
        };

      # IDs extraidos do manifest.json de cada .xpi. O do Stylus vem do
      # slug `styl-us` — `stylus` no AMO e um tema, nao a extensao.
      addons = {
        ublock = addon {
          short = "ublock-origin";
          extid = "uBlock0@raymondhill.net";
          sha256 = "11sjm9z9csa0p37xzdbb6mn0wnw6bq91c3yq9dj70qs5c1c42x2v";
        };
        bitwarden = addon {
          short = "bitwarden-password-manager";
          extid = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
          sha256 = "05ws6fzinz17ldhq71i3hn2kbja8qzj6j00gvgljy2b5wfbjsjij";
        };
        containers = addon {
          short = "multi-account-containers";
          extid = "@testpilot-containers";
          sha256 = "0is4q4bgzgr74f7809w711higsli7ys215lf8ykiagrn8m42jsih";
        };
        darkreader = addon {
          short = "darkreader";
          extid = "addon@darkreader.org";
          sha256 = "1ask1268la6f3zf49412wx7zyjya4haw2m6ry73ic5kndl4wa1pb";
        };
        stylus = addon {
          short = "styl-us";
          extid = "{7a7a4a92-a2a0-41d1-9fd7-1e92480d612d}";
          sha256 = "10bhb6hbdv20vwxa3f8nxnczcbxygcpj4dkyp54sg134mbbfzm2i";
        };
      };
    in
    let
      # globalExtensions aninha as extensões sob "policies", inerte. Aqui sobem
      # para a raiz, no mesmo arquivo das demais policies.
      extPolicies = lib.mapAttrs' (
        _name: pkg:
        lib.nameValuePair pkg.addonId {
          installation_mode = "force_installed";
          install_url = "file://${pkg.outPath}/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}/${pkg.addonId}.xpi";
        }
      ) addons;

      firefoxPkg = pkgs.firefox.override {
        extraPoliciesFiles = [
          (pkgs.writeText "ff-policies.json" (
            builtins.toJSON (policies // { ExtensionSettings = extPolicies; })
          ))
        ];
      };
    in
    {
      programs.firefox = {
        enable = true;
        package = firefoxPkg;

        languagePacks = [
          "pt-BR"
          "en-US"
        ];

        # pkcs11Modules = [ pkgs.opensc ];

        # Mantém os .xpi no build (é daqui que vem o caminho acima).
        globalExtensions = builtins.attrValues addons;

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
            "services.sync.engine.prefs" = true;
            "services.sync.engine.tabs" = true;
            "services.sync.engine.urlbar" = true;
            "services.sync.engine.formhistory" = true;
            "services.sync.engine.extsettings" = true;

            # Senhas nao vao pelo Sync do Firefox: o Bitwarden sincroniza.
            "services.sync.engine.passwords" = false;

            # Gerenciador do Firefox desligado: quem guarda senha e o
            # Bitwarden. Some com o prompt de captura, o autofill e o
            # gerador, para nao conflitar com a extensao.
            "signon.rememberSignons" = false;
            "signon.autofillForms" = false;
            "signon.generation.enabled" = false;
            "signon.formlessCapture.enabled" = false;
            "signon.passwordEditCapture.enabled" = false;
            "signon.privateBrowsingCapture.enabled" = false;
            "signon.userInputRequiredToCapture.enabled" = false;
            "signon.showAutoCompleteFooter" = false;
            "signon.autofillForms.autocompleteOff" = true;
            "signon.autofillForms.http" = false;
            "signon.storeWhenAutocompleteOff" = false;
            "signon.recipes.remoteRecipes.enabled" = false;
            "signon.firefoxRelay.feature" = false;
            "signon.backup.enabled" = false;
            "browser.formfill.enable" = false;

            # Barra lateral com abas verticais.
            "sidebar.revamp" = true;
            "sidebar.verticalTabs" = true;
            "sidebar.position_start" = true;
            "sidebar.visibility" = "always-show";

            # O tema GNOME do Stylix arredonda a area de conteudo quando
            # sidebar.revamp.round-content-area esta ligado, o que cria a
            # borda colorida em volta dos sites. Desligado: a pagina ocupa
            # a janela inteira.
            "sidebar.revamp.round-content-area" = false;

            # Idioma. general.useragent.locale é legada: o Firefox só a
            # espelha para intl.locale.requested.
            "intl.locale.requested" = "pt-BR";
            "intl.multilingual.enabled" = true;
            "intl.accept_languages" = "pt-BR,pt,en-US,en";
            "accept_languages" = "pt-BR,pt,en-US,en";
            "general.useragent.locale" = "pt-BR";
            "browser.search.region" = "BR";
            "browser.search.isUS" = false;
            "distribution.searchplugins.defaultLocale" = "pt-BR";

            "privacy.trackingprotection.enabled" = true;
            "privacy.trackingprotection.pbmode.enabled" = true;
            "privacy.trackingprotection.socialtracking.enabled" = true;
            "privacy.trackingprotection.cryptomining.enabled" = true;
            "privacy.trackingprotection.fingerprinting.enabled" = true;
            "privacy.trackingprotection.allow_list.baseline.enabled" = false;
            "privacy.donottrackheader.enabled" = true;
            "privacy.globalprivacycontrol.enabled" = true;
            "privacy.resistFingerprinting" = false;
            "privacy.resistFingerprinting.pbmode" = false;
            "privacy.resistFingerprinting.letterboxing" = false;
            "privacy.firstparty.isolate" = true;
            "privacy.partition.network_state" = true;
            "privacy.partition.serviceWorkers" = true;
            "privacy.partition.blob" = true;
            "privacy.sanitize.sanitizeOnShutdown" = false;

            # O Firefox 156 migrou a limpeza para o sufixo _v2; as prefs v1
            # ainda existem no default mas não são mais o que a UI usa.
            # Nada e apagado ao fechar. A limpeza manual fica no
            # about:preferences#privacy ("Limpar dados ao fechar").
            "privacy.clearOnShutdown_v2.browsingHistoryAndDownloads" = false;
            "privacy.clearOnShutdown_v2.cache" = false;
            "privacy.clearOnShutdown_v2.cookiesAndStorage" = false;
            "privacy.clearOnShutdown_v2.downloads" = false;
            "privacy.clearOnShutdown_v2.formdata" = false;
            "privacy.clearOnShutdown_v2.historyFormDataAndDownloads" = false;
            "privacy.clearOnShutdown_v2.siteSettings" = false;

            "network.cookie.cookieBehavior" = 5;
            "network.http.referer.XOriginPolicy" = 0;
            "network.http.referer.XOriginTrimmingPolicy" = 2;
            "network.http.referer.defaultPolicy" = 2;
            "network.proxy.allow_hijacking_localhost" = false;

            # DoH em modo "max": sem fallback para o DNS do sistema, que
            # vazaria as queries. O resolvedor do sistema continua
            # responsavel pelos dominios internos.
            "network.trr.mode" = 3;
            "network.trr.uri" = "https://dns.quad9.net/dns-query";
            "network.trr.custom_uri" = "https://dns.quad9.net/dns-query";
            "network.trr.bootstrapAddr" = "9.9.9.9";
            "network.trr.exclude-etc-hosts" = true;

            "network.prefetch-next" = true;
            "network.predictor.enabled" = true;
            "network.dns.disablePrefetch" = true;
            "network.dns.disablePrefetchFromHTTPS" = true;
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
            # Tema escuro. O valor é uma string: "0" = dark, "1" = light,
            # "2" = seguir o sistema. Forçar dark faz o Firefox também
            # declarar prefers-color-scheme: dark para os sites.
            "layout.css.prefers-color-scheme.content-override" = "0";
            "layout.css.prefers-color-scheme.content-override.mac" = "0";
            "extensions.activeThemeID" = "firefox-compact-dark@mozilla.org";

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

            # O Stylix define o nome das fontes, mas não o tamanho da
            # serif. Sem isto, texto serifado nos sites fica com o default
            # do Firefox (16) em vez do tamanho de aplicação do sistema (10
            # -> 13px, o mesmo do variable). Também fixa os fallbacks, que
            # o Firefox resolve sozinho quando a Nerd Font não está instalada.
            "font.size.serif.x-western" = 13;
            "font.size.serif.x-urw" = 13;
            "font.size.serif.x-cjk" = 13;
            "font.size.sans-serif.x-western" = 13;
            "font.size.sans-serif.x-urw" = 13;
            "font.size.sans-serif.x-cjk" = 13;
            "font.size.monospace.x-cjk" = 15;
            "font.default.x-western" = "sans-serif";
            "font.default.x-urw" = "sans-serif";
            "font.default.x-cjk" = "sans-serif";
            "font.list.sans-serif.x-western" = "UbuntuSans Nerd Font, sans-serif";
            "font.list.serif.x-western" = "UbuntuSans Nerd Font, sans-serif";
            "font.list.monospace.x-western" = "JetBrainsMono Nerd Font, monospace";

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

          # Os favoritos vêm da conta Firefox via Sync. Não se declara nada
          # aqui: `bookmarks.enable` já é false por default, e o tipo tem
          # coerção que trataria qualquer attrsets como lista de favoritos.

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

  hosts.Alfa.nixos = { ... }: {
    environment.etc."policies.json".source = builtins.toFile "policies.json" (builtins.toJSON policies);
  };
}

# Plasma 6 gerenciado pelo plasma-manager (home-manager).
#
# O que NÃO aparece aqui de propósito:
#   * workspace.theme / colorScheme / cursor / iconTheme / wallpaper — o Stylix
#     é o dono dessas chaves. Ele escreve em /etc/xdg (xdg.systemDirs.config)
#     e o plasma-manager escreve em ~/.config, então os dois convivem; definir
#     aqui de novo só faria os dois brigarem no primeiro login.
#   * kwin.tiling — é o tiling nativo do KWin 6. Quem faz o tiling aqui é o
#     Karousel (ver karousel.nix); ligar os dois conflita.
#   * fonts — também do Stylix.
#
# overrideConfig = false é obrigatório. Com true, o plasma-manager apaga os
# arquivos de config do KDE listados em resetFiles a cada `switch`, o que
# derrubaria o tema do Stylix.
{
  config,
  inputs,
  lib,
  ...
}:
{
  flake-file.inputs.plasma-manager = {
    url = "github:nix-community/plasma-manager";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  hosts.Alfa.home = lib.mkIf (config.desktop == "kde") (
    { pkgs, ... }:
    let
      desktopNames = lib.map (i: "Desktop ${toString i}") (lib.range 1 4);
    in
    {
      imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

      programs.plasma = {
        enable = true;
        # `[$i]`: o System Settings não consegue mais sobrescrever o que está aqui.
        immutableByDefault = true;
        overrideConfig = false;

        krunner = {
          position = "center";
          historyBehavior = "enableAutoComplete";
          activateWhenTypingOnDesktop = false;
        };

        session.sessionRestore = {
          restoreOpenApplicationsOnLogin = "startWithEmptySession";
          excludeApplications = [
            "plasmashell"
            "ksmserver"
          ];
        };

        workspace = {
          # Clique no desktop seleciona em vez de abrir (comportamento de tiling).
          clickItemTo = "select";
          enableMiddleClickPaste = true;
          tooltipDelay = 300;
          soundTheme = "freedesktop";
        };

        desktop = {
          icons = {
            arrangement = "topToBottom";
            alignment = "left";
            lockInPlace = true;
            size = 2;
            sorting = {
              mode = "name";
              descending = false;
              foldersFirst = true;
            };
          };
          mouseActions = {
            leftClick = "applicationLauncher";
            middleClick = "switchWindow";
            rightClick = "contextMenu";
            verticalScroll = "switchVirtualDesktop";
          };
        };

        kwin = {
          # Alinha com o `button-layout` já setado no dconf (módulo kde.nix).
          titlebarButtons = {
            left = [ ];
            right = [
              "minimize"
              "maximize"
              "close"
            ];
          };

          borderlessMaximizedWindows = true;

          virtualDesktops = {
            number = builtins.length desktopNames;
            rows = 1;
            names = desktopNames;
          };

          # O tema do Stylix já é escuro; o night light brigaria em cima dele.
          nightLight.enable = false;

          effects = {
            blur.enable = true;
            blur.strength = 5;
            blur.noiseStrength = 4;

            dimInactive.enable = true;
            dimAdminMode.enable = false;
            translucency.enable = true;

            # O Karousel reposiciona janelas o tempo todo; efeitos que
            # conflitam com isso ficam desligados.
            wobblyWindows.enable = false;
            fallApart.enable = false;
            slideBack.enable = false;
            snapHelper.enable = false;
            cube.enable = false;
            shakeCursor.enable = false;
            hideCursor.enable = false;
            fps.enable = false;

            windowOpenClose.animation = "glide";
            desktopSwitching.animation = "slide";
            minimization.animation = "magiclamp";
            minimization.duration = 150;
          };
        };

        # Uma barra em cima, minimalista.
        panels = [
          {
            location = "top";
            height = 44;
            hiding = "none";
            opacity = "adaptive";
            alignment = "center";
            screen = "all";
            widgets = [
              {
                kickoff = {
                  icon = "nix-snowflake-white";
                  showButtonsFor = "powerAndSession";
                };
              }
              "org.kde.plasma.panelspacer"
              {
                iconTasks = {
                  appearance.iconSpacing = "small";
                  launchers = [ "preferred://filemanager" ];
                };
              }
              "org.kde.plasma.panelspacer"
              {
                systemTray = {
                  icons = {
                    spacing = "small";
                    scaleToFit = false;
                  };
                };
              }
              {
                digitalClock = {
                  time.format = "24h";
                  time.showSeconds = "never";
                  date.enable = true;
                  date.position = "besideTime";
                  calendar.firstDayOfWeek = "sunday";
                  calendar.showWeekNumbers = true;
                };
              }
              "org.kde.plasma.showdesktop"
            ];
          }
        ];

        shortcuts = {
          kwin = {
            # Niri: Meta+Q fecha, Meta+F maximiza, Meta+Tab alterna janelas.
            "Window Close" = "Meta+Q";
            "Window Maximize" = "Meta+F";
            "Window Minimize" = "Meta+H";
            "Walk Through Windows" = [
              "Alt+Tab"
              "Meta+Tab"
            ];
            "Walk Through Windows (Reverse)" = [
              "Alt+Shift+Tab"
              "Meta+Shift+Tab"
            ];

            # Niri: Meta+1..9 troca de workspace.
            "Switch to Desktop 1" = "Meta+1";
            "Switch to Desktop 2" = "Meta+2";
            "Switch to Desktop 3" = "Meta+3";
            "Switch to Desktop 4" = "Meta+4";
            "Move Window to Desktop 1" = "Meta+Shift+1";
            "Move Window to Desktop 2" = "Meta+Shift+2";
            "Move Window to Desktop 3" = "Meta+Shift+3";
            "Move Window to Desktop 4" = "Meta+Shift+4";

            # ---- Karousel ----
            # O script registra cada ação no kwin como "karousel-<nome>",
            # então os overrides vivem neste mesmo grupo. O QML só passa a
            # sequência para o KGlobalAccel; o que está no kglobalshortcutsrc
            # tem precedência (o daemon marca a ação como não-fresh e ignora
            # o autoload). Por isso dá para remapear 100% daqui.
            #
            # Mapeamento "estilo niri". Os defaults do Karousel (Meta+A/D/W/S,
            # Meta+[N], Meta+Shift+[N]) colidiam com o KDE ou com os atalhos
            # acima; só o que colide é remapeado.
            "karousel-window-toggle-floating" = "Meta+Space";
            "karousel-focus-left" = "Meta+Left";
            "karousel-focus-right" = "Meta+Right";
            "karousel-focus-up" = "Meta+Up";
            "karousel-focus-down" = "Meta+Down";
            "karousel-focus-start" = "Meta+Home";
            "karousel-focus-end" = "Meta+End";
            "karousel-window-move-left" = "Meta+Shift+Left";
            "karousel-window-move-right" = "Meta+Shift+Right";
            "karousel-window-move-up" = "Meta+Shift+Up";
            "karousel-window-move-down" = "Meta+Shift+Down";
            "karousel-window-move-start" = "Meta+Shift+Home";
            "karousel-window-move-end" = "Meta+Shift+End";
            # Niri: Meta+W = toggle-column-tabbed-display.
            "karousel-column-toggle-stacked" = "Meta+W";
            "karousel-column-move-left" = "Meta+Ctrl+Shift+Left";
            "karousel-column-move-right" = "Meta+Ctrl+Shift+Right";
            "karousel-column-move-start" = "Meta+Ctrl+Shift+Home";
            "karousel-column-move-end" = "Meta+Ctrl+Shift+End";
            # Niri: Meta+Plus / Meta+Minus mudam a largura da coluna.
            # "Meta++" e não "Meta+Equal": Qt só entende o nome do caractere
            # em PortableText, "Equal" daria Key_unknown.
            "karousel-column-width-increase" = "Meta++";
            "karousel-column-width-decrease" = "Meta+-";
            # Niri: Meta+Shift+R alterna as larguras de coluna.
            "karousel-cycle-preset-widths" = "Meta+Shift+R";
            "karousel-cycle-preset-widths-reverse" = "Meta+Ctrl+Shift+R";
            "karousel-columns-width-equalize" = "Meta+Ctrl+X";
            "karousel-columns-squeeze-left" = "Meta+Ctrl+A";
            "karousel-columns-squeeze-right" = "Meta+Ctrl+D";
            "karousel-grid-scroll-focused" = "Meta+Alt+Return";
            "karousel-grid-scroll-left-column" = "Meta+Alt+A";
            "karousel-grid-scroll-right-column" = "Meta+Alt+D";
            "karousel-grid-scroll-left" = "Meta+Alt+PgUp";
            "karousel-grid-scroll-right" = "Meta+Alt+PgDown";
            "karousel-grid-scroll-start" = "Meta+Alt+Home";
            "karousel-grid-scroll-end" = "Meta+Alt+End";
            "karousel-screen-switch" = "Meta+Ctrl+Return";

            # Meta+[N] / Meta+Shift+[N] já são do KWin (trocar/mover desktop),
            # então as colunas do Karousel vão para Ctrl / Alt.
            "karousel-focus-1" = "Meta+Ctrl+1";
            "karousel-focus-2" = "Meta+Ctrl+2";
            "karousel-focus-3" = "Meta+Ctrl+3";
            "karousel-focus-4" = "Meta+Ctrl+4";
            "karousel-focus-5" = "Meta+Ctrl+5";
            "karousel-focus-6" = "Meta+Ctrl+6";
            "karousel-focus-7" = "Meta+Ctrl+7";
            "karousel-focus-8" = "Meta+Ctrl+8";
            "karousel-focus-9" = "Meta+Ctrl+9";
            "karousel-window-move-to-column-1" = "Meta+Alt+1";
            "karousel-window-move-to-column-2" = "Meta+Alt+2";
            "karousel-window-move-to-column-3" = "Meta+Alt+3";
            "karousel-window-move-to-column-4" = "Meta+Alt+4";
            "karousel-window-move-to-column-5" = "Meta+Alt+5";
            "karousel-window-move-to-column-6" = "Meta+Alt+6";
            "karousel-window-move-to-column-7" = "Meta+Alt+7";
            "karousel-window-move-to-column-8" = "Meta+Alt+8";
            "karousel-window-move-to-column-9" = "Meta+Alt+9";
          };

          plasmashell."activate application launcher" = "Meta+D";
        };

        hotkeys.commands = {
          lock = {
            comment = "Bloquear a tela imediatamente";
            key = "Meta+Ctrl+L";
            command = "qdbus org.freedesktop.ScreenSaver /ScreenSaver Lock";
            logs.enabled = false;
          };
        };

        kscreenlocker = {
          autoLock = true;
          timeout = 10;
          lockOnResume = false;
          passwordRequired = true;
          passwordRequiredDelay = 10;
        };

        window-rules = [
          {
            description = "plasmashell fora do taskbar e do pager";
            match.window-class.value = "plasmashell";
            match.window-class.type = "regex";
            apply = {
              skip-taskbar.value = true;
              skip-pager.value = true;
            };
          }
          {
            description = "widgets do painel fora do pager";
            match.window-class.value = "plasmashell|org\\.kde\\.plasmashell";
            match.window-class.type = "regex";
            apply.skip-pager.value = true;
          }
        ];

        windows.allowWindowsToRememberPositions = true;

        searchPlugins.webSearchKeywords = {
          preferred = [
            "google"
            "duckduckgo"
            "github"
            "nixpkgs"
          ];
          extra = {
            google = {
              keys = [
                "g"
                "google"
              ];
              query = ''https://www.google.com/search?q=\{@}'';
            };
            duckduckgo = {
              keys = [
                "ddg"
                "duck"
              ];
              query = ''https://duckduckgo.com/?q=\{@}'';
            };
            github = {
              keys = [
                "gh"
                "github"
              ];
              query = ''https://github.com/search?q=\{@}'';
            };
            nixpkgs = {
              keys = [
                "np"
                "nix"
                "nixpkgs"
              ];
              query = ''https://search.nixos.org/packages?channel=unstable&query=\{@}'';
            };
          };
        };

        powerdevil = {
          general.pausePlayersOnSuspend = true;
          batteryLevels = {
            lowLevel = 20;
            criticalLevel = 5;
            criticalAction = "hibernate";
          };
          AC = {
            turnOffDisplay.idleTimeout = "never";
            autoSuspend.action = "nothing";
          };
          battery = {
            turnOffDisplay.idleTimeout = 300;
            autoSuspend.action = "hibernate";
            autoSuspend.idleTimeout = 900;
          };
        };
      };

      home.packages = [ pkgs.kdePackages.spectacle ];
    }
  );
}

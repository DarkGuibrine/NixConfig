# Karousel: tiling scrollável horizontal, no estilo do niri.
#
# Instalação: o KWin carrega scripts de `kwin/scripts/` em qualquer
# QStandardPaths::GenericDataLocation, e ~/.local/share é um deles. O
# kpackagetool6 (feito pelo deriv) já deixa a estrutura correta em
# $out/share/kwin/scripts/karousel, então basta expor esse diretório.
#
# Configuração: o script usa KWin.readConfig(), que lê o grupo
# `Script-karousel` do kwinrc (o sufixo vem do KPlugin.Id em metadata.json).
# Os atalhos ficam em kglobalshortcutsrc, grupo `kwin`, chave
# `karousel-<nome>` — estão em kde-plasma.nix junto do resto dos atalhos.
#
# Limitação do upstream, não contornável: o Karousel não suporta múltiplos
# monitores, nem janelas "em todos os desktops" ou "em todas as atividades".
{
  config,
  lib,
  ...
}:
{
  hosts.Alfa.home = lib.mkIf (config.desktop == "kde") (
    { pkgs, ... }:
    let
      karousel = pkgs.kdePackages.karousel;

      # Espelha o preset-column-widths do niri.nix: 1/3, 1/2, 2/3 e 1280px
      # fixo. O Karousel ordena e deduplica os valores, então a ordem aqui
      # é só cosmeticamente crescente.
      presetWidths = "33%, 50%, 67%, 1280px";

      # Regras de tiling em JSON, no schema do Karousel: class e caption são
      # regex, tile decide se a janela entra na grade.
      windowRules = builtins.toJSON [
        # Infraestrutura do Plasma e dialogs de sistema: sempre flutuam.
        {
          class = "(org\\.kde\\.)?plasmashell";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?plasma-krunner";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?krunner";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?polkit-kde-authentication-agent-1";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?kded6";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?ksmserver";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?kwin_wayland";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?spectacle";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?org.kde.plasma.zoom";
          tile = false;
        }

        # Utilitários que não fazem sentido lado a lado.
        {
          class = "(org\\.kde\\.)?kcalc";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?kruler";
          tile = false;
        }
        {
          class = "wl-copy|wl-paste";
          caption = "wl-clipboard";
          tile = false;
        }
        {
          class = "yakuake";
          tile = false;
        }
        {
          class = "steam";
          caption = "Steam Big Picture Mode";
          tile = false;
        }
        {
          class = "zoom";
          caption = "Zoom Cloud Meetings|zoom|zoom <2>";
          tile = false;
        }

        # IDEs: o splash flutua, os dialogs de arquivo entram na grade.
        {
          class = "jetbrains-.*";
          caption = "splash";
          tile = false;
        }
        {
          class = "jetbrains-.*";
          caption = "Unstash Changes|Paths Affected by stash@.*";
          tile = true;
        }
      ];
    in
    {
      home.packages = [
        karousel
        # Animação de move/resize disparado por script. O Karousel reposiciona
        # janelas constantemente; sem isso tudo "salta" na tela.
        pkgs.kwin-script-geometry-change
      ];

      home.file.".local/share/kwin/scripts/karousel" = {
        source = "${karousel}/share/kwin/scripts/karousel";
        recursive = true;
      };

      programs.plasma.configFile.kwinrc = {
        Plugins = {
          karouselEnabled = true;
          kwin4_effect_geometry_changeEnabled = true;
        };

        # Grupo "Script-" + pluginId, onde o KWin.readConfig do script lê.
        "Script-karousel" = {
          # O niri usa gaps = 2. Aqui há um respiro na borda da tela e o
          # espaço entre colunas.
          gapsOuterTop = 8;
          gapsOuterBottom = 8;
          gapsOuterLeft = 8;
          gapsOuterRight = 8;
          gapsInnerHorizontal = 4;
          gapsInnerVertical = 4;

          stackOffsetX = 8;
          stackOffsetY = 32;

          presetWidths = presetWidths;
          manualScrollStep = 200;
          verticalResizeStep = 32;

          # Foco acompanha o cursor, como no niri.
          cursorFollowsFocus = true;
          untileOnDrag = true;
          reMaximize = true;
          resizeNeighborColumn = true;

          # A coluna focada fica sempre no meio da tela.
          scrollingCentered = true;
          scrollingLazy = true;
          scrollingGrouped = false;

          # Fora da tela fica esmaecido em vez de sumir.
          offScreenOpacity = 90;

          gestureScroll = true;
          gestureScrollStep = 1920;

          tiledKeepBelow = true;
          floatingKeepAbove = true;
          skipSwitcher = false;
          noLayering = false;

          windowRules = windowRules;

          # Regex dos desktops que recebem tiling. ".*" = todos.
          tiledDesktops = ".*";
        };
      };
    }
  );
}

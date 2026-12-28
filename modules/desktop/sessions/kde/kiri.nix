{
  flake.modules.homeManager.desktop-kde =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      colors = config.lib.stylix.colors;
      kiriPackage = osConfig.programs.kiri.package;

      # Regras padrão do Kiri (proteção da UI do Plasma) + regras compatíveis do Umbriel.
      windowRules = [
        {
          class = "(org\\.kde\\.)?plasmashell";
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
          class = "(org\\.kde\\.)?kcalc";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?kfind";
          tile = true;
        }
        {
          class = "(org\\.kde\\.)?kruler";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?krunner";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?yakuake";
          tile = false;
        }
        {
          class = "(org\\.kde\\.)?spectacle";
          tile = false;
        }
        {
          class = "wl-copy|wl-paste";
          caption = "wl-clipboard";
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
        {
          class = "(org\\.mozilla\\.)?(firefox|firefox-esr|librewolf|zen|floorp|waterfox)";
          caption = "Picture-in-Picture";
          tile = false;
        }
        {
          class = "(org\\.chromium\\.Chromium|com\\.google\\.Chrome|com\\.brave\\.Browser|chromium|chromium-browser|[Gg]oogle-chrome|brave-browser|vivaldi-stable|microsoft-edge|opera)";
          caption = "Picture in picture";
          tile = false;
        }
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
        {
          appId = "^(Emulator|zenity|xdg-desktop-portal|org\\.pulseaudio\\.pavucontrol)$";
          tile = false;
        }
        {
          title = "^(Open File|Select|Choose a wallpaper|Open Folder|Save As|Library|Choose Where to Download|File Operation Progress|Rename|Copy Files|Move Files|Search Files)";
          tile = false;
        }
        {
          title = "^(Picture-in-Picture|Picture in picture)$";
          tile = false;
          floatingPosition = {
            x = 20;
            y = 20;
            relativeTo = "bottom-right";
          };
        }
        {
          appId = "^(steam_proton|steam_app.*|retroarch|gamescope)$";
          fullscreen = true;
        }
      ];

      settings = {
        gapsOuterTop = 3;
        gapsOuterBottom = 3;
        gapsOuterLeft = 3;
        gapsOuterRight = 3;
        gapsInnerHorizontal = 3;
        gapsInnerVertical = 3;
        presetWidths = "33.333%, 50%, 66.667%";
        presetHeights = "33.333%, 50%, 66.667%";
        defaultColumnWidth = "50%";
        columnWidthSet = "25%, 50%, 75%, 100%";
        centerGridWhenFits = true;
        dynamicDesktops = true;
        emptyDesktopAboveFirst = false;
        desktopAutoBackAndForth = false;
        focusFollowsMouse = false;
        cursorFollowsFocus = false;
        edgeScroll = false;
        dndEdgeViewScrollTriggerWidth = 40;
        dndEdgeViewScrollDelay = 100;
        dndEdgeViewScrollMaxSpeed = 2000;
        cornerRadius = 5;
        focusRingEnabled = true;
        focusRingWidth = 2;
        focusRingUseAccent = false;
        focusRingActiveColor = "#${colors.base0B}FF";
        focusRingInactiveColor = "#${colors.base04}FF";
        focusRingUrgentColor = "#${colors.base08}FF";
        borderEnabled = false;
        shadowEnabled = true;
        shadowSoftness = 10;
        shadowOffsetX = 2;
        shadowOffsetY = 2;
        shadowSpread = 0;
        shadowUnderTiled = true;
        shadowColor = "#${colors.base00}CC";
        # Vazio preserva o papel de parede do Plasma; preenchido pinta um fundo sólido sobre ele.
        backgroundColor = "";
        insertHintEnabled = true;
        insertHintUseAccent = false;
        insertHintColor = "#${colors.base0B}80";
        animationsOff = false;
        animationsSlowdown = 1.0;
        animWindowOpen = "ease-out-cubic 200";
        animWindowClose = "ease-out-quad 150";
        animWindowMovement = "ease-out-cubic 250";
        animWindowResize = "spring 1 800 0.0001";
        animHorizontalViewMovement = "ease-out-cubic 250";
        animWorkspaceSwitch = "ease-out-cubic 250";
        animOverviewOpenClose = "ease-out-cubic 300";
        pointerBinds = "Alt+WheelScrollUp=focus-left;Alt+WheelScrollDown=focus-right;Alt+Shift+WheelScrollUp=column-move-left;Alt+Shift+WheelScrollDown=column-move-right;Alt+MouseMiddle=overview";
        windowRules = builtins.toJSON windowRules;
      };

      formatValue =
        value: if builtins.isBool value then (if value then "true" else "false") else toString value;

      # O `kiri-mode import` decodifica escapes do KConfig antes de gravar via kwriteconfig6.
      escapeKconfig = value: lib.replaceStrings [ "\\" ] [ "\\\\" ] value;

      settingsText =
        lib.concatStringsSep "\n" (
          lib.mapAttrsToList (key: value: "${key}=${escapeKconfig (formatValue value)}") settings
        )
        + "\n";
    in
    {
      xdg.configFile."kiri/settings.conf".text = settingsText;

      home.activation.kiriSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        XDG_CONFIG_HOME="${config.xdg.configHome}" \
          ${kiriPackage}/bin/kiri-mode --quiet import "${config.xdg.configHome}/kiri/settings.conf"
      '';

      home.activation.kiriMode = lib.hm.dag.entryAfter [ "writeBoundary" "kiriKeybinds" ] ''
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 \
          --file "${config.xdg.configHome}/kwinrc" \
          --group Plugins --key kiriEnabled true --notify || true
        if [ -n "''${WAYLAND_DISPLAY:-}" ] \
          && [ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" ] \
          && ${pkgs.procps}/bin/pgrep -x kwin_wayland >/dev/null 2>&1; then
          XDG_CONFIG_HOME="${config.xdg.configHome}" \
            ${kiriPackage}/bin/kiri-mode --no-osd kiri >/dev/null 2>&1 || true
        fi
      '';
    };
}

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
      kiriPackage = osConfig.programs.kiri.package;

      # Ações do Kiri com a tecla Mod do Umbriel traduzida para Alt.
      # O Kiri guarda no máximo duas teclas por ação (key1_* e key2_*).
      keyBinds = {
        "focus-left" = [
          "Alt+Left"
          "Alt+H"
        ];
        "focus-right" = [
          "Alt+Right"
          "Alt+L"
        ];
        "focus-up" = [
          "Alt+Up"
          "Alt+K"
        ];
        "focus-down" = [
          "Alt+Down"
          "Alt+J"
        ];
        "focus-start" = [ "Alt+Home" ];
        "focus-end" = [ "Alt+End" ];
        "focus-window-previous" = [ "Alt+`" ];
        "column-move-left" = [
          "Alt+Shift+Left"
          "Alt+Shift+H"
        ];
        "column-move-right" = [
          "Alt+Shift+Right"
          "Alt+Shift+L"
        ];
        "column-move-start" = [ "Alt+Shift+Home" ];
        "column-move-end" = [ "Alt+Shift+End" ];
        "window-swap-left" = [ "Alt+Ctrl+Left" ];
        "window-swap-right" = [ "Alt+Ctrl+Right" ];
        "window-consume-or-expel-left" = [ "Alt+Backspace" ];
        "column-toggle-tabbed" = [ "Alt+W" ];
        "column-width-maximize" = [ "Alt+F" ];
        "window-maximize-to-edges" = [ "Alt+M" ];
        "window-toggle-fullscreen" = [ "Alt+F11" ];
        "window-toggle-floating" = [ "Alt+G" ];
        "window-switch-focus-floating-tiling" = [ "Alt+Shift+G" ];
        "grid-scroll-focused" = [ "Alt+C" ];
        "window-close" = [
          "Alt+Q"
          "Alt+F4"
        ];
        "overview" = [ "Alt+O" ];
        "show-hotkey-overlay" = [ "Alt+Shift+/" ];
        "column-toggle-pin-start" = [ "Alt+Shift+P" ];
        "column-width-set-1" = [ "Alt+[" ];
        "column-width-set-2" = [ "Alt+-" ];
        "column-width-set-3" = [ "Alt+]" ];
        "column-width-set-4" = [ "Alt+=" ];
        "cycle-preset-widths" = [ "Alt+Shift+Y" ];
        "window-height-cycle-presets" = [ "Alt+Ctrl+Y" ];
        "window-height-cycle-presets-reverse" = [ "Alt+Ctrl+Shift+Y" ];
        "desktop-next" = [ "Alt+PgDown" ];
        "desktop-previous" = [ "Alt+PgUp" ];
        "desktop-previous-used" = [ "Alt+0" ];
      }
      // builtins.listToAttrs (
        lib.concatLists (
          builtins.genList (
            i:
            let
              n = i + 1;
            in
            [
              {
                name = "desktop-${toString n}";
                value = [ "Alt+${toString n}" ];
              }
              {
                name = "window-move-to-desktop-${toString n}";
                value = [ "Alt+Shift+${toString n}" ];
              }
            ]
          ) 9
        )
      );

      keyFields = builtins.listToAttrs (
        lib.concatLists (
          lib.mapAttrsToList (
            action: keys:
            builtins.genList (
              i:
              let
                n = i + 1;
              in
              {
                name = "key${toString n}_${lib.replaceStrings [ "-" ] [ "_" ] action}";
                value = builtins.elemAt keys i;
              }
            ) (lib.min 2 (builtins.length keys))
          ) keyBinds
        )
      );

      keybindsText =
        lib.concatStringsSep "\n" (lib.mapAttrsToList (key: value: "${key}=${value}") keyFields) + "\n";

      commandBinds = {
        "kiri-bind-lock" = {
          key = "Alt+Shift+L";
          name = "Kiri: lock session";
          exec = "loginctl lock-session";
        };
        "kiri-bind-logout" = {
          key = "Alt+Escape";
          name = "Kiri: logout";
          exec = "dbus-send --session --print-reply --dest=org.kde.Shutdown /Shutdown org.kde.Shutdown.logout";
        };
        "kiri-bind-settings" = {
          key = "Alt+Comma";
          name = "Kiri: system settings";
          exec = "systemsettings";
        };
        "kiri-bind-calc" = {
          key = "Alt+Shift+C";
          name = "Kiri: calculator";
          exec = "kcalc";
        };
      };

      desktopEntry = entry: ''
        [Desktop Entry]
        Type=Application
        Name=${entry.name}
        Exec=${entry.exec}
        NoDisplay=true
        StartupNotify=false
        X-KDE-GlobalAccel-CommandShortcut=true
        X-KDE-Shortcuts=${entry.key}
      '';
    in
    {
      xdg.configFile."kiri/keybinds.conf".text = keybindsText;

      xdg.dataFile = lib.mapAttrs' (
        name: entry: lib.nameValuePair "applications/${name}.desktop" { text = desktopEntry entry; }
      ) commandBinds;

      home.activation.kiriKeybinds = lib.hm.dag.entryAfter [ "writeBoundary" "kiriSettings" ] ''
        homeConfig="${config.xdg.configHome}"
        if [ -f "$homeConfig/kwinrc" ]; then
          ${pkgs.gawk}/bin/awk -F= '
            /^\[/ { inside = ($0 == "[Script-kiri]") }
            inside && /^key[12]_/ { print $1 }
          ' "$homeConfig/kwinrc" | while IFS= read -r key; do
            ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 \
              --file "$homeConfig/kwinrc" --group Script-kiri --key "$key" --delete || true
          done
        fi

        XDG_CONFIG_HOME="$homeConfig" \
          ${kiriPackage}/bin/kiri-mode --quiet import "$homeConfig/kiri/keybinds.conf"

        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --notify \
          --file "$homeConfig/kglobalshortcutsrc" --group services --group "kitty.desktop" \
          --key _launch "$(printf 'Alt+T\tAlt+Return\tCtrl+Alt+T')" || true
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --notify \
          --file "$homeConfig/kglobalshortcutsrc" --group services --group "org.kde.dolphin.desktop" \
          --key _launch "$(printf 'Alt+E\tAlt+Ctrl+E\tMeta+E')" || true
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --notify \
          --file "$homeConfig/kglobalshortcutsrc" --group services --group "org.kde.krunner.desktop" \
          --key _launch "$(printf 'Meta\tSearch\tAlt+Space\tAlt+D\tAlt+F2')" || true
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --notify \
          --file "$homeConfig/kglobalshortcutsrc" --group services --group "org.kde.spectacle.desktop" \
          --key RectangularRegionScreenShot "$(printf 'Print\tMeta+Shift+Print\tAlt+Shift+S')" || true

        ${pkgs.kdePackages.kservice}/bin/kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
      '';
    };
}

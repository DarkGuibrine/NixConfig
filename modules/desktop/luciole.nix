{ inputs, lib, ... }:
{
  flake.modules.nixos.desktop-luciole =
    { config, pkgs, ... }:
    {
      imports = [ inputs.luciole.nixosModules.default ];

      programs.luciole.enable = true;

      # GVfs provê lixeira (`trash:///`) e montagens GIO (SFTP, SMB e WebDAV) exigidas pelo Luciole
      services.gvfs.enable = true;

      # Registra `luciole.portal` e os serviços D-Bus de sessão (`FileChooser` e `FileManager1`)
      xdg.portal.extraPortals = lib.optional (
        config.programs.luciole.package != null
      ) config.programs.luciole.package;

      # Helpers recomendados pelo upstream para miniaturas de vídeo (filmstrips), PDF, 7z cifrado e TLS GIO
      environment.systemPackages = with pkgs; [
        _7zz
        ffmpegthumbnailer
        glib-networking
        poppler-utils
      ];
    };
  flake.modules.homeManager.desktop-luciole =
    { lib, ... }:
    {
      imports = [ inputs.luciole.homeModules.default ];

      # Remove uma única vez overrides antigos da GUI para a config declarativa valer integralmente.
      home.activation.lucioleResetGuiOverrides = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
        sentinel="$HOME/.config/luciole/.nix-stylix-v1-clean"
        if [ ! -e "$sentinel" ]; then
          run mkdir -p "$HOME/.config/luciole"
          if [ -e "$HOME/.config/luciole/settings.toml" ]; then
            run mv -f "$HOME/.config/luciole/settings.toml" "$HOME/.config/luciole/settings.toml.pre-nix-reset"
          fi
          run touch "$sentinel"
        fi
      '';

      # `config.toml` declarativo validado no build; a GUI grava em `settings.toml`.
      programs.luciole = {
        enable = true;
        checkConfig = true;
        settings = {
          schema_version = 1;
          browser = {
            view_mode = "list";
            expandable_folders = true;
            date_format = "friendly";
            time_format = "24h";
            browse_archives = true;
            calculate_folder_sizes = true;
            show_hidden = false;
            show_preview = true;
            preview_width = 320;
            chooser_show_preview = true;
            chooser_start_folder = "last";
            sidebar_tree = true;
            show_drives = true;
            use_ssd = true;
            compact_menus = true;
            context_menu_icons = true;
            single_window = true;
            always_show_status_bar = true;
            remember_folder_views = true;
            background_opacity = 0.94;
            corner_radius_scale = 1.0;
            terminal_command = "kitty";
            directories_first = true;
            thumbnail_policy = "local";
            # Vídeos até 512 MiB geram miniatura.
            thumbnail_max_file_mib = 512;
            restore_last_window = true;
          };
        };
      };

      xdg.dataFile = {
        "luciole/scripts/abrir-no-zed.sh" = {
          executable = true;
          text = ''
            #!/bin/sh
            set -eu
            if [ "$#" -gt 0 ]; then
              exec zed "$@"
            fi
            exec zed "$PWD"
          '';
        };
        "luciole/scripts/abrir-terminal.sh" = {
          executable = true;
          text = ''
            #!/bin/sh
            set -eu
            if [ "$#" -gt 0 ] && [ -d "$1" ]; then
              exec kitty --directory "$1"
            fi
            exec kitty
          '';
        };
        "luciole/scripts/copiar-caminho.sh" = {
          executable = true;
          text = ''
            #!/bin/sh
            set -eu
            if [ "$#" -gt 0 ]; then
              printf '%s\n' "$@" | wl-copy
            else
              printf '%s\n' "$PWD" | wl-copy
            fi
          '';
        };
        "luciole/scripts/copiar-uri.py" = {
          executable = true;
          text = ''
            #!/usr/bin/env python3
            import pathlib
            import subprocess
            import sys

            paths = [pathlib.Path(p).resolve() for p in sys.argv[1:]] or [pathlib.Path.cwd()]
            uris = [p.as_uri() for p in paths]
            subprocess.run(["wl-copy"], input="\n".join(uris) + "\n", text=True, check=True)
          '';
        };
        "luciole/scripts/comprimir-zip.py" = {
          executable = true;
          text = ''
            #!/usr/bin/env python3
            import pathlib
            import sys
            import zipfile

            paths = [pathlib.Path(p).resolve() for p in sys.argv[1:]]
            if not paths:
                sys.exit(0)
            base = paths[0].parent
            out = base / f"{paths[0].name}.zip"
            with zipfile.ZipFile(out, "w", compression=zipfile.ZIP_DEFLATED) as archive:
                for path in paths:
                    if path.is_dir():
                        for child in path.rglob("*"):
                            if child.is_file():
                                try:
                                    arcname = child.relative_to(base)
                                except ValueError:
                                    arcname = child.name
                                archive.write(child, arcname)
                    elif path.is_file():
                        try:
                            arcname = path.relative_to(base)
                        except ValueError:
                            arcname = path.name
                        archive.write(path, arcname)
          '';
        };
        "luciole/scripts/extrair-aqui.py" = {
          executable = true;
          text = ''
            #!/usr/bin/env python3
            import pathlib
            import subprocess
            import sys

            suffixes = (".tar.zst", ".tar.gz", ".tar.xz", ".tar.bz2", ".zip", ".7z", ".rar", ".tar")
            for arg in sys.argv[1:]:
                path = pathlib.Path(arg).resolve()
                if not path.is_file():
                    continue
                stem = path.name + "-extraido"
                for suffix in suffixes:
                    if path.name.lower().endswith(suffix):
                        stem = path.name[: -len(suffix)]
                        break
                dest = path.with_name(stem)
                dest.mkdir(exist_ok=True)
                subprocess.run(["7zz", "x", "-y", "-o" + str(dest), str(path)], check=False)
          '';
        };
      };

      # Instalar não muda o handler de `inode/directory`; declara aqui.
      xdg.mimeApps.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
    };
}

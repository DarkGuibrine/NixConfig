{ lib, ... }:
{
  nixos.desktop-luciole =
    {
      config,
      inputs,
      pkgs,
      ...
    }:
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
  home.desktop-luciole =
    { inputs, ... }:
    {
      imports = [ inputs.luciole.homeModules.default ];

      # `config.toml` declarativo validado em tempo de build (`checkConfig = true`);
      # alterações pela interface gráfica permanecem isoladas e graváveis em `settings.toml`.
      programs.luciole = {
        enable = true;
        checkConfig = true;
        settings = {
          schema_version = 1;
          browser = {
            view_mode = "list";
            show_hidden = false;
            show_preview = true;
            chooser_show_preview = true;
            compact_menus = true;
            background_opacity = 0.94;
            terminal_command = "kitty";
            directories_first = true;
            thumbnail_policy = "local";
          };
        };
      };
    };
}

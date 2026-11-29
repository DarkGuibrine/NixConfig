{ config, lib, ... }:
let
  isNoctaliaDesktop = builtins.elem config.desktop [
    "umbriel"
    "hyprland"
    "niri"
    "mango"
  ];
in
{
  home.desktop-luciole = lib.mkIf isNoctaliaDesktop (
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
    }
  );
}

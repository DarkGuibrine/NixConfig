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
  roles.desktop.nixos = lib.mkIf isNoctaliaDesktop (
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
    }
  );
}

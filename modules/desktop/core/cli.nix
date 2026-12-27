# CLI do usuário desktop, diretórios XDG, git/delta/starship/btop/yazi/zellij.
{ inputs, lib, ... }:
{
  flake.modules.homeManager.desktop =
    { config, pkgs, ... }:
    {
      imports = [ inputs.nix-index-database.homeModules.nix-index ];

      home = {
        pointerCursor.enable = true;

        # Utilitários base (fastfetch, fd, ripgrep, unrar) já vêm de `modules/system/base.nix`.
        packages = with pkgs; [
          tea
          tree
          wlr-randr
        ];
      };

      xdg.userDirs = {
        enable = true;
        createDirectories = true;
        setSessionVariables = false;
        desktop = "${config.home.homeDirectory}/Desktop";
        download = "${config.home.homeDirectory}/Downloads";
        templates = "${config.home.homeDirectory}/Modelos";
        publicShare = "${config.home.homeDirectory}/Público";
        documents = "${config.home.homeDirectory}/Documentos";
        music = "${config.home.homeDirectory}/Músicas";
        pictures = "${config.home.homeDirectory}/Imagens";
        videos = "${config.home.homeDirectory}/Vídeos";
        projects = "${config.home.homeDirectory}/Projetos";
      };

      programs = {
        fish.enable = true;
        nix-index.enable = true;
        nix-index-database.comma.enable = true;
        fzf.enable = true;
        vivid.enable = true;
        eza.enable = true;
        zoxide.enable = true;
        lazygit.enable = true; # tema vem do Stylix
        bat.enable = true;

        git = {
          enable = true;
          package = pkgs.gitFull;
          settings = {
            user = {
              email = "me@darkgui.com.br";
              name = "DarkGuibrine";
            };
            credential.helper = "${pkgs.gitFull}/bin/git-credential-libsecret";
          };
        };

        delta = {
          enable = true;
          enableGitIntegration = true;
          options.syntax-theme = "base16-stylix";
        };

        # `settings` mescla com a paleta `base16` que o Stylix injeta.
        starship = {
          enable = true;
          settings = lib.fromTOML (builtins.readFile ../../system/assets/starship.toml);
        };

        btop = {
          enable = true;
          extraConfig = builtins.readFile ../assets/btop.conf;
        };

        yazi = {
          enable = true;
          enableFishIntegration = true;
          shellWrapperName = "y";
          settings = {
            mgr = {
              show_hidden = false;
              sort_by = "natural";
              sort_dir_first = true;
            };
          };
        };

        zellij = {
          enable = true;
          settings = {
            default_shell = "fish";
            pane_frames = false;
            simplified_ui = true;
            copy_on_select = true;
          };
        };
      };
    };
}

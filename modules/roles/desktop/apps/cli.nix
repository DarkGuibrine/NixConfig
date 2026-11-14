{ lib, ... }:
{
  roles.desktop = {
    nixos =
      { pkgs, ... }:
      {
        # No perfil `desktop`, o Starship fica no Home Manager (integrado ao Stylix)
        programs = {
          starship.enable = false;
          fish.shellAliases = {
            gs = "git status -s";
          };
        };

        environment.systemPackages = with pkgs; [
          glib.bin
          xapp
          nvme-cli
        ];
      };

    home =
      {
        config,
        inputs,
        pkgs,
        ...
      }:
      {
        imports = [ inputs.nix-index-database.homeModules.nix-index ];

        home = {
          stateVersion = "25.11";
          fileOverlapResolution = "override";
          pointerCursor.enable = true;
          backupFileExtension = "bak";

          # Utilitários base (fastfetch, fd, ripgrep, unrar) já vêm de `modules/common/base.nix`.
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
                email = "darkgui@protonmail.com";
                name = "DarkGui";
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
            settings = lib.fromTOML (builtins.readFile ./starship/starship.toml);
          };

          btop = {
            enable = true;
            extraConfig = builtins.readFile ./btop/btop.conf;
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
  };
}

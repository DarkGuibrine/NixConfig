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
            gitupdate = "git add -A && git commit -m";
          };
        };

        environment.systemPackages = with pkgs; [
          glib.bin
          xapp
          nvme-cli
        ];
      };

    home =
      { inputs, pkgs, ... }:
      {
        imports = [ inputs.nix-index-database.homeModules.nix-index ];

        home = {
          stateVersion = "25.11";
          fileOverlapResolution = "override";
          pointerCursor.enable = true;
          backupFileExtension = "bak";

          # Utilitários base (fastfetch, fd, ripgrep, unrar) já vêm de `modules/common/base.nix`.
          packages = with pkgs; [
            tree
            wlr-randr
          ];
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
            settings = {
              user = {
                email = "darkgui@protonmail.com";
                name = "DarkGui";
              };
              credential.helper = "libsecret";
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
        };
      };
  };
}

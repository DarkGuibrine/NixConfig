{
  common.nixos =
    { lib, pkgs, ... }:
    {
      programs = {
        # Fish Shell - Shell interativo padrão em todas as máquinas
        fish = {
          enable = true;
          shellAliases =
            let
              syncOmega = "rsync -az --delete --exclude-from=/etc/nixos/.gitignore /etc/nixos/ omega:/etc/nixos/";
              deployOmega = "deploy /etc/nixos#omega && ${syncOmega}";
            in
            {
              upd = "nh os switch -a";
              updo = deployOmega;
              upda = "nh os switch -a && ${deployOmega}";
              flakeadd = "pushd /etc/nixos && nix run .#write-flake && nix flake lock && popd";
              deploy-all = "deploy /etc/nixos && ${syncOmega}";
              deploy-omega = deployOmega;
              deploy-alfa = "deploy /etc/nixos#Alfa";
            };
        };

        # Auto-switch para fish apenas em sessões bash interativas (preserva scp/rsync/scripts/deploy-rs)
        bash.interactiveShellInit = ''
          if [[ $- == *i* && -z "''${BASH_EXECUTION_STRING:-}" ]]; then
            parent=$(ps --no-header --pid=$PPID --format=comm 2>/dev/null || true)
            if [[ $parent != "fish" ]]; then exec ${pkgs.fish}/bin/fish --login; fi
          fi
        '';

        # Em servidores/máquinas sem Home Manager (como omega), habilita Starship via NixOS;
        # no perfil `desktop` o Home Manager + Stylix assumem a configuração do Starship.
        starship = {
          enable = lib.mkDefault true;
          presets = [ "nerd-font-symbols" ];
        };
      };
    };

  roles.desktop.nixos = {
    programs.starship.enable = false;
  };
}

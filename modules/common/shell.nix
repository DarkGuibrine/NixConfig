{
  common.nixos =
    { lib, pkgs, ... }:
    {
      programs = {
        # Fish Shell - Shell interativo padrão em todas as máquinas
        fish = {
          enable = true;
          shellAliases = {
            upd = "nh os switch -a";
            flakeadd = "pushd /etc/nixos && nix run .#write-flake && nix flake lock && popd";
          };
        };

        # Auto-switch para fish apenas em sessões bash interativas fora de nix develop
        # (preserva scp/rsync/scripts/deploy-rs e devShells).
        bash.interactiveShellInit = ''
          if [[ $- == *i* && -z "''${BASH_EXECUTION_STRING:-}" && -z "''${IN_NIX_SHELL:-}" ]]; then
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
}

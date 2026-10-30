let
  common =
    { pkgs, ... }:
    {
      programs = {
        # Fish Shell - Shell interativo padrão
        fish = {
          enable = true;
          shellAliases = {
            upd = "nh os switch -a";
            flakeadd = "pushd /etc/nixos && nix run .#write-flake && nix flake lock && popd";
          };
        };

        # Auto-switch para fish apenas em sessões bash interativas (preserva scp/rsync/scripts)
        bash.interactiveShellInit = ''
          if [[ $- == *i* && -z "''${BASH_EXECUTION_STRING:-}" ]]; then
            parent=$(ps --no-header --pid=$PPID --format=comm 2>/dev/null || true)
            if [[ $parent != "fish" ]]; then exec ${pkgs.fish}/bin/fish --login; fi
          fi
        '';
      };
    };
in
{
  hosts = {
    Alfa.nixos = common;
    omega.nixos = {
      imports = [ common ];

      # No Alfa o Starship fica no Home Manager (integrado ao Stylix);
      # o omega não usa HM, então habilita pelo módulo do NixOS.
      programs.starship = {
        enable = true;
        presets = [ "nerd-font-symbols" ];
      };
    };
  };
}

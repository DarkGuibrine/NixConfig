{ ... }:
let
  common =
    { pkgs, ... }:
    {
      # Fish Shell - Shell padrão
      programs.fish.enable = true;

      # Auto-switch para fish no bash interativo (evita loops)
      programs.bash.interactiveShellInit = ''
        if [[ $- == *i* && -z "$${BASH_EXECUTION_STRING:-}" ]]; then
          parent=$(ps --no-header --pid=$PPID --format=comm 2>/dev/null || true)
          if [[ $parent != "fish" ]]; then exec ${pkgs.fish}/bin/fish --login; fi
        fi
      '';

      # Starship Prompt - Dono único (o HM também configurava, em conflito)
      programs.starship = {
        enable = true;
        presets = [ "nerd-font-symbols" ];
      };

      # Fish Aliases
      programs.fish.shellAliases = {
        upd = "nh os switch -a";
        flakeadd = "pushd /etc/nixos && nix run .#write-flake && nix flake lock && popd";
      };
    };
in
{
  hosts.Alfa.nixos = common;
  hosts.omega.nixos = common;
}

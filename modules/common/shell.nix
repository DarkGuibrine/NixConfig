# Shell padrão: fish + starship, com migração segura desde o bash.
# O exec só ocorre em shell interativo p/ não quebrar scp/rsync/ssh não-interativo.
{ pkgs, ... }:
{
  programs.fish.enable = true;
  # Troca bash -> fish só em shell interativo (não quebra scp/rsync).
  programs.bash.interactiveShellInit = ''
    if [[ $- == *i* && -z "''${BASH_EXECUTION_STRING:-}" ]]; then
      parent=$(ps --no-header --pid=$PPID --format=comm 2>/dev/null || true)
      if [[ $parent != "fish" ]]; then exec ${pkgs.fish}/bin/fish --login; fi
    fi
  '';
  programs.starship = {
    enable = true;
    presets = [ "nerd-font-symbols" ];
  };
  programs.fish.shellAliases = {
    upd = "nh os switch -a";
  };
}

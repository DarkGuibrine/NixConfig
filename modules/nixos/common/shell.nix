{ config, ... }:
{
  common.nixos =
    { lib, pkgs, ... }:
    {
      programs = {
        # Atuin - Histórico de shell pesquisável e sincronizado via omega (NetBird wt0)
        # `daemon.enable = true` grava comandos via Unix socket assíncrono sem travar o prompt em locks SQLite
        atuin = {
          enable = true;
          daemon.enable = true;
          enableFishIntegration = true;
          enableBashIntegration = true;
          settings = {
            auto_sync = true;
            sync_frequency = "5m";
            sync_address = "http://${config.inventory.netbirdIps.omega}:8889";
            search_mode = "fuzzy";
            filter_mode_shell_up_key_binding = "directory";
            style = "compact";
            inline_height = 20;
            enter_accept = true;
          };
        };

        # Fish Shell - Shell interativo padrão em todas as máquinas
        fish = {
          enable = true;
          shellAliases = {
            upd = "nh os switch -a";
            pinupd = "pushd /etc/nixos && nix run .#tack -- update && popd";
            pinlook = "pushd /etc/nixos && nix run .#tack -- look && popd";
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

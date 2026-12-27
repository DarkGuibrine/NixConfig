{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.shell =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      tokenFile = config.shell.ghTokenFile;
    in
    {
      options.shell.ghTokenFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          Token do GitHub lido sob demanda por `with-gh-token` (gh, tack). Nunca é
          exportado na sessão, para não vazar a processos filhos como agentes de IA.
        '';
      };

      config.programs = {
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
            sync_address = "http://${inventory.netbirdIps.omega}:8889";
            search_mode = "fuzzy";
            filter_mode_shell_up_key_binding = "directory";
            style = "compact";
            inline_height = 20;
            enter_accept = true;
          };
        };

        fish = {
          enable = true;
          shellAliases = {
            upd = "just -d /etc/nixos -f /etc/nixos/justfile switch";
            pinupd = "with-gh-token just -d /etc/nixos -f /etc/nixos/justfile pinupd";
            pinlook = "with-gh-token just -d /etc/nixos -f /etc/nixos/justfile pinlook";
          };
          interactiveShellInit = ''
            function with-gh-token
                ${lib.optionalString (tokenFile != null) ''
                  if test -r ${tokenFile}
                      env GH_TOKEN=(cat ${tokenFile}) $argv
                      return
                  end
                ''}
                command $argv
            end
          ''
          + lib.optionalString (tokenFile != null) ''
            function gh --wraps gh
                with-gh-token gh $argv
            end
          '';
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
        # A paleta explícita cobre o omega, que não tem Stylix para injetar `base16`.
        starship = {
          enable = lib.mkDefault true;
          presets = [ "nerd-font-symbols" ];
          settings = lib.fromTOML (builtins.readFile ./assets/starship.toml) // {
            palette = "catppuccin-mocha";
            palettes.catppuccin-mocha = {
              base00 = "#1e1e2e";
              base01 = "#181825";
              base02 = "#313244";
              base03 = "#45475a";
              base04 = "#585b70";
              base05 = "#cdd6f4";
              base06 = "#f5e0dc";
              base07 = "#b4befe";
              base08 = "#f38ba8";
              base09 = "#fab387";
              base0a = "#f9e2af";
              base0b = "#a6e3a1";
              base0c = "#94e2d5";
              base0d = "#89b4fa";
              base0e = "#cba6f7";
              base0f = "#f2cdcd";
            };
          };
        };
      };
    };
}

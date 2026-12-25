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
            upd = "nh os switch -a";
            pinupd = "pushd /etc/nixos && with-gh-token nix run .#tack -- update && popd";
            pinlook = "pushd /etc/nixos && with-gh-token nix run .#tack -- look && popd";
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
            palette = "tokyo-night-moon";
            palettes.tokyo-night-moon = {
              base00 = "#1a1b26";
              base01 = "#1f2335";
              base02 = "#2f334d";
              base03 = "#444a73";
              base04 = "#828bb8";
              base05 = "#c8d3f5";
              base06 = "#b4c2f0";
              base07 = "#d6e0ff";
              base08 = "#f7768e";
              base09 = "#ff9e64";
              base0a = "#e0af68";
              base0b = "#9ece6a";
              base0c = "#86e1fc";
              base0d = "#7aa2f7";
              base0e = "#bb9af7";
              base0f = "#c53b53";
            };
          };
        };
      };
    };
}

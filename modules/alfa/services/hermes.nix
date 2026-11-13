{
  hosts.Alfa = {
    # Descomente quando adicionar `hermes-env` em `secrets/alfa.yaml` (`sops secrets/alfa.yaml`)
    # para injetar tokens de gateway (Telegram/Discord) ou chaves de API extras.
    # nixos = {
    #   sops.secrets."hermes-env" = {
    #     owner = "gui";
    #     mode = "0400";
    #   };
    # };

    home =
      {
        inputs,
        pkgs,
        ...
      }:
      let
        inherit (pkgs.stdenv.hostPlatform) system;
      in
      {
        imports = [
          inputs.hermes-agent.homeManagerModules.default
        ];

        programs.hermes-agent = {
          enable = true;
          desktop.enable = true;
        };

        services.hermes-agent = {
          enable = true;
          workingDirectory = "/home/gui";

          # Backend + Web Dashboard local em 127.0.0.1 (também atende o Hermes Desktop)
          backend = {
            mode = "dashboard";
            host = "127.0.0.1";
          };

          # Descomente quando configurar um token de bot (Telegram, Discord, etc.) via sops:
          # gateway.enable = true;
          # environmentFiles = [
          #   osConfig.sops.secrets."hermes-env".path
          # ];

          # Ferramentas extras disponíveis no PATH do agente (inclui `agy` para plugins Antigravity)
          extraPackages = [
            inputs.antigravity-nix.packages.${system}.google-antigravity-cli
            pkgs.fd
            pkgs.jq
            pkgs.gh
          ];

          # MCP Servers integrados declarativamente
          mcpServers = {
            nixos = {
              command = "${pkgs.mcp-nixos}/bin/mcp-nixos";
            };
          };

          # Identidade e instruções permanentes carregadas de $HERMES_HOME/SOUL.md
          hermesHomeFiles = {
            "SOUL.md" = ''
              Você é o Hermes, assistente pessoal do Gui no workstation NixOS (Alfa).

              Diretrizes:
              - Responda em português do Brasil por padrão, de forma direta e técnica.
              - Este sistema usa NixOS com Flakes, flake-parts, import-tree, flake-file, Home Manager e sops-nix em /etc/nixos.
              - Ao alterar /etc/nixos/modules/flake/inputs.nix, lembre de rodar `nix run .#write-flake`.
              - Nunca escreva segredos em texto puro na Nix store; use sops-nix.
              - Sempre verifique comandos e opções reais antes de sugerir mudanças destrutivas.
            '';
          };

          # Mesclado em ~/.hermes/config.yaml mantendo escolhas feitas via CLI/TUI intactas
          settings = {
            terminal = {
              backend = "local";
            };
            compression = {
              enabled = true;
              threshold = 0.85;
            };
          };
        };
      };
  };
}

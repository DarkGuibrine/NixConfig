# code-server nativo (substitui o container linuxserver/code-server).
#
# Diferenças em relação ao container:
#   * a senha vira hash argon2 declarado no Nix, não PASSWORD em .env;
#   * o workspace deixa de ser um bind mount read-write de root e passa a ser
#     o home do usuário `code-server`;
#   * `sudo` some: o nativo roda como o próprio usuário, sem senha de sudo no
#     ambiente. Se precisar de privilégio, use `services.code-server.extraGroups`.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf;
  cfg = config.selfHost;
in
{
  config.hosts.omega.nixos = mkIf cfg.enable.codeServer {
    services.code-server = {
      enable = true;

      user = "nixos";
      extraGroups = [
        "docker"
        "networkmanager"
      ];

      host = "127.0.0.1";
      port = 8443;
      listenOn = "127.0.0.1";

      auth = "password";

      # Gere o hash com:
      #   nix run nixpkgs#libargon2 -- "SUA_SENHA" -e
      # O hash entra no store (é hash, não a senha), mas ainda assim vale
      # rotacionar se o arquivo for parar em repo público.
      hashedPassword = "SUBSTITUA_PELO_HASH_ARGON2";

      options = {
        # O proxy é o nginx: relative + proxy evita redirect para a porta.
        "proxy-relative-uris" = "false";
        "abs-proxy-base-url" = "https://code.darkgui.com.br";
        "disable-telemetry" = "true";
        "disable-update-check" = "true";
      };
    };
  };
}

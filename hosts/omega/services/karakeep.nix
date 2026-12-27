{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega = _: {
    # karakeep 0.36.0 ainda fixa pnpm 11.27.0, marcado inseguro no nixpkgs (CVE-2026-151531/151532).
    nixpkgs.config.permittedInsecurePackages = [ "pnpm-11.27.0" ];

    # Bookmarks / Read-Later com busca Meilisearch e auto-tag via llama.cpp do Alfa (NetBird)
    services.karakeep = {
      enable = true;
      browser.enable = true;
      meilisearch.enable = true;
      extraEnvironment = {
        HOSTNAME = "127.0.0.1";
        PORT = "3002";
        DISABLE_SIGNUPS = "true";
        NEXTAUTH_URL = "https://links.${inventory.domain}";
        DISABLE_NEW_RELEASE_CHECK = "true";
        OPENAI_BASE_URL = "http://${inventory.netbirdIps.alfa}:11434/v1";
        OPENAI_API_KEY = "llama-cpp-local";
        INFERENCE_TEXT_MODEL = "qwen3-8b";
        INFERENCE_LANG = "portuguese";
      };
    };
  };
}

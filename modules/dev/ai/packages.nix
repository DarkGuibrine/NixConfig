# Pacotes de usuário para agentes de IA, IDEs agenticas e conhecimento.
{ inputs, ... }:
{
  flake.modules.homeManager.dev =
    { pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
      antigravityPkgs = inputs.antigravity-nix.packages.${system};
    in
    {
      home.packages = with pkgs; [
        antigravity-acp
        antigravityPkgs.default # Google Antigravity 2.0 Base App
        antigravityPkgs.google-antigravity-cli # Google Antigravity CLI (agy)
        antigravityPkgs.google-antigravity-ide # Google Antigravity IDE
        lmstudio
        opencode-desktop

        defuddle
        obsidian
        obsidian-headless
      ];
    };
}

{
  roles.dev = {
    nixos =
      { pkgs, ... }:
      {
        # Mantém dependências de devShells (nix-direnv / nix develop) após `nh clean`
        nix.settings = {
          keep-outputs = true;
          keep-derivations = true;
        };

        environment.systemPackages = with pkgs; [
          cisco-packet-tracer_9
          gcc
          gnumake
          mcp-nixos
          php
        ];
      };

    home =
      { inputs, pkgs, ... }:
      let
        inherit (pkgs.stdenv.hostPlatform) system;
        antigravityPkgs = inputs.antigravity-nix.packages.${system};
      in
      {
        home.packages = with pkgs; [
          # --- Linguagens, Toolchains & LSPs ---
          bun
          nil
          nixd
          nodejs
          pmbootstrap
          python3
          uv

          # --- IDEs, Agentes IA & Engines ---
          antigravity-acp
          antigravityPkgs.default # Google Antigravity 2.0 Base App
          antigravityPkgs.google-antigravity-cli # Google Antigravity CLI (agy)
          antigravityPkgs.google-antigravity-ide # Google Antigravity IDE
          godot
          lmstudio
          opencode-desktop
          wordcraft
        ];

        programs = {
          direnv = {
            enable = true;
            nix-direnv.enable = true;
          };
          zed-editor.enable = true;
          opencode.enable = true;
        };
      };
  };
}

{ inputs, ... }:
{
  common.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # Configuração do Nix (Lix)
      nix = {
        package = pkgs.lixPackageSets.latest.lix;
        nixPath = lib.mapAttrsToList (key: _: "${key}=flake:${key}") config.nix.registry;
        registry.nixpkgs.flake = inputs.nixpkgs;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          extra-experimental-features = lib.mkDefault [ "flake-self-attrs" ];
          accept-flake-config = true;
          trusted-users = [
            "root"
            "@wheel"
          ];
          # 0/auto = detecta automaticamente. Remover qualquer um dos dois
          # regride para 1 (builds serializados), porque esse é o default do Nix.
          cores = lib.mkDefault 0;
          max-jobs = lib.mkDefault "auto";
          warn-dirty = false;
          builders-use-substitutes = true;
          http-connections = 50;
        };
      };

      # Sops-nix: chave SSH do host pronta para descriptografar segredos em qualquer máquina
      sops = {
        defaultSopsFormat = lib.mkDefault "yaml";
        age.sshKeyPaths = lib.mkDefault [ "/etc/ssh/ssh_host_ed25519_key" ];
      };

      environment.systemPackages = with pkgs; [
        age
        deploy-rs
        sops
        ssh-to-age
      ];

      # Permitir pacotes unfree
      nixpkgs.config.allowUnfree = true;

      nixpkgs.overlays = [
        # Correção temporária para o hash mismatch de node_modules no opencode 2.2.5
        (_final: prev: {
          opencode = prev.opencode.overrideAttrs (old: {
            node_modules = old.node_modules.overrideAttrs (_: {
              outputHash = "sha256-prx9dX7kUvs/E3zopkaPk5LXh3xJAy5sZeum/W8L7cA=";
            });
          });
        })
      ];

      programs = {
        # nh - NixOS Helper
        nh = {
          enable = true;
          clean = {
            enable = true;
            extraArgs = "--keep-since 8d --keep 7";
          };
          flake = "/etc/nixos";
        };

        # nix-ld - Dynamic linker para binários pré-compilados não-Nix
        nix-ld.enable = true;
      };
    };
}

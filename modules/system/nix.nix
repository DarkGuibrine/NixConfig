{ inputs, ... }:
{
  flake.modules.nixos.nix =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      nix = {
        # Lix do branch main (snapshot do nixpkgs, já no cache). Remotos só via ssh-ng://: ssh:// sai na 2.97.
        package = pkgs.lixPackageSets.git.lix;
        channel.enable = false;
        nixPath = lib.mapAttrsToList (key: _: "${key}=flake:${key}") config.nix.registry;
        registry = {
          nixpkgs.flake = inputs.nixpkgs;
          home-manager.flake = inputs.home-manager;
        };
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          # Desativa consultas HTTP remotas ao registro global de flakes (usa apenas nix.registry declarativo)
          flake-registry = "";
          accept-flake-config = false;
          # Restrito a root para impedir escalonamento de privilégio sem senha via socket do nix-daemon
          trusted-users = [ "root" ];
          # 0/auto = detecta automaticamente. Remover qualquer um dos dois
          # regride para 1 (builds serializados), porque esse é o default do Nix.
          cores = lib.mkDefault 0;
          max-jobs = lib.mkDefault "auto";
          warn-dirty = false;
          builders-use-substitutes = true;
          http-connections = 50;
          # 10 s (em vez dos 5 s default) evita rajada de retry contra o `ncro`
          # quando centenas de narinfo chegam em paralelo e ele segura a conexão
          # enquanto consulta os upstreams.
          connect-timeout = 10;
          fallback = true;
          log-lines = 25;
          # Proteção contra disco cheio durante rebuilds/deploys
          min-free = lib.mkDefault (2 * 1024 * 1024 * 1024);
          max-free = lib.mkDefault (6 * 1024 * 1024 * 1024);
        };
      };

      # Sops-nix: chave SSH do host pronta para descriptografar segredos em qualquer máquina
      sops = {
        defaultSopsFormat = lib.mkDefault "yaml";
        age.sshKeyPaths = lib.mkDefault [ "/etc/ssh/ssh_host_ed25519_key" ];
      };

      # Só o essencial para inspecionar/gerenciar o host. Tooling de construção
      # e diagnóstico vive em `modules/system/dev-tools.nix` (`dev-tools`) e no devShell.
      environment.systemPackages = with pkgs; [
        age
        nh
        sops
        ssh-to-age
      ];

      nixpkgs.config.allowUnfree = true;

      programs = {
        nh = {
          enable = true;
          clean = {
            enable = true;
            extraArgs = "--keep-since 8d --keep 7";
          };
          flake = "/etc/nixos";
        };

        nix-ld.enable = true;
      };
    };
}

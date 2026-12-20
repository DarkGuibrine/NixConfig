# Receitas do dia a dia. Espelham o pipeline do CI; nada aqui é obrigatório.
set shell := ["bash", "-euo", "pipefail", "-c"]

# Pipeline completo do CI (fmt, lint, flake check, dry-build dos hosts)
check:
    nix run .#check

# Formata e roda os lints rápidos
fmt:
    nix fmt
    nix develop -c statix check -i '.tack/**' .
    nix develop -c deadnix --fail --exclude '.tack/**' .

# Aplica no Alfa (host local)
switch *ARGS:
    nh os switch -a {{ARGS}}

# Constrói e ativa no próximo boot do Alfa, sem reiniciar agora
boot:
    nh os boot -a

# Mostra o que seria construído/baixado para o Alfa, sem ativar (nh >= 4.5)
dry:
    nh os build --dry .

# Diff de versões contra o sistema em execução
diff:
    nvd diff /run/current-system "$(nix build .#nixosConfigurations.Alfa.config.system.build.toplevel --no-link --print-out-paths)"

# Publica na VPS (deploy-rs com magicRollback); o deploy-rs 1.0.0 omite --no-check-sigs no nix copy.
omega:
    #!/usr/bin/env bash
    set -euo pipefail
    profile=$(nix build --no-link --print-out-paths .#deploy.nodes.omega.profiles.system.path)
    target=$(nix eval --raw .#deploy.nodes.omega.sshUser)@$(nix eval --raw .#deploy.nodes.omega.hostname)
    nix copy --no-check-sigs --to "ssh-ng://$target" "$profile"
    deploy /etc/nixos#omega

# Verifica se todo pin do tack está travado
drift:
    nix run .#drift

# Atualiza um pin específico e conferir custo antes com `nix run .#tack -- look`
pin NAME:
    nix run .#tack -- update {{NAME}}

# Renderiza o diagrama de topologia (nix-topology) em result-topology
topology:
    nix build .#topology.x86_64-linux.config.output -o result-topology
    readlink -f result-topology

# Gera o relatório do nixos-facter do Alfa (precisa de root; pede a senha do sudo)
facter:
    sudo "$(nix build --no-link --print-out-paths .#nixosConfigurations.Alfa.pkgs.nixos-facter)/bin/nixos-facter" -o hosts/alfa/hardware/facter.json
    sudo chown "$(id -u):$(id -g)" hosts/alfa/hardware/facter.json
    git add hosts/alfa/hardware/facter.json

# Diff de pacotes do Alfa com e sem o facter (depois de `just facter`)
facter-diff:
    nix run .#nixosConfigurations.Alfa.config.hardware.facter.debug.nvd

# Audita CVEs conhecidos nos pacotes do sistema ativo
audit:
    nix develop -c vulnix --system

# Valida Noctalia/Umbriel/Luciole com os binários pinados; WARN inesperado falha.
verify-config:
    #!/usr/bin/env bash
    set -euo pipefail
    host=Alfa
    user=gui

    echo "==> Noctalia"
    nc=$(nix build --no-link --print-out-paths \
      ".#nixosConfigurations.$host.config.home-manager.users.$user.xdg.configFile.\"noctalia/config.toml\".source")
    nb=$(nix build --no-link --print-out-paths \
      ".#nixosConfigurations.$host.config.home-manager.users.$user.programs.noctalia.package")
    log=$(mktemp)
    "$nb/bin/noctalia" config validate "$nc" 2>&1 | tee "$log"
    unexpected=$(grep WARN "$log" | grep -vE 'unrecognized widget type|no loaded plugin' || true)
    if [ -n "$unexpected" ]; then
      echo "WARN não esperado na config do Noctalia:" >&2
      echo "$unexpected" >&2
      exit 1
    fi

    echo "==> Umbriel"
    ub=$(nix build --no-link --print-out-paths \
      ".#nixosConfigurations.$host.config.home-manager.users.$user.xdg.configFile.\"umbriel/config.toml\".source")
    ubp=$(nix build --no-link --print-out-paths \
      ".#nixosConfigurations.$host.config.home-manager.users.$user.programs.umbriel.package")
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    mkdir -p "$tmp/umbriel" "$tmp/state" "$tmp/rt"
    cp "$ub" "$tmp/umbriel/config.toml"
    XDG_CONFIG_HOME="$tmp" XDG_STATE_HOME="$tmp/state" XDG_RUNTIME_DIR="$tmp/rt" \
      "$ubp/bin/umbriel" config validate

    echo "==> Luciole"
    nix build --no-link \
      ".#nixosConfigurations.$host.config.home-manager.users.$user.xdg.configFile.\"luciole/config.toml\".source"

    echo "OK: configs válidas"

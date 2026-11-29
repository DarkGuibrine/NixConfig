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

# Diff de versões contra o sistema em execução
diff:
    out=$(nix build .#nixosConfigurations.Alfa.config.system.build.toplevel --no-link --print-out-paths)
    nvd diff /run/current-system "$out"

# Publica na VPS (deploy-rs com magicRollback)
omega:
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

# Audita CVEs conhecidos nos pacotes do sistema ativo
audit:
    nix develop -c vulnix --system

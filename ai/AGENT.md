# AGENT.md — Ponto de entrada para agentes de IA

> **Arquivo canônico:** [`AGENTS.md`](./AGENTS.md). Ele contém o guia completo
> (arquitetura dendritic, segurança, matriz de risco, checklist e convenções).
> Este arquivo existe apenas para harnesses que procuram `AGENT.md`; em caso de
> divergência, **`AGENTS.md` vence**.

## Resumo (detalhes em `AGENTS.md`)

1. `flake.nix` e `.tack/default.nix` não são editados à mão — use `nix run .#tack -- add|rm|update`.
2. Cada arquivo é uma feature: declare `flake.modules.nixos.<nome>` e/ou `flake.modules.homeManager.<nome>`; nunca `imports = [ ./arquivo ]`.
   Sem `specialArgs`: `inputs`/`inventory` por closure; host em `config.host.*` (HM: `osConfig.host.*`).
3. Hosts listam suas features em `modules`/`homeModules` e guardam o conteúdo próprio em `flake.modules.nixos.<hostname>`.
4. Segredos: só nomes de chaves; nunca `sops -d`, nunca segredo em `environment`.
5. Valide com `just check` (ou o checklist da Seção 5 do `AGENTS.md`) e commite.

## Protocolo de contexto

Leia `ai/brain/00-INDEX.md` e `ai/brain/01-ARQUITETURA-E-HOSTS.md` antes de editar
módulos; consulte o grafo (`nix run .#graphify-nix`, `graphify query ...`) antes
de mexer em opções compartilhadas; registre decisões/bugs em `ai/brain/`.

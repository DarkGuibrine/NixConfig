# AGENTS.md — ponto de entrada

O guia completo está em **[`ai/AGENTS.md`](ai/AGENTS.md)**: arquitetura dendritic,
matriz de risco, regras de segredo, checklist de validação, convenções de commit e
protocolo de contexto (notas em `ai/brain/`, grafo do Graphify).

**Resumo executável**

1. `flake.nix` e `.tack/default.nix` não são editados à mão — use `nix run .#tack`.
2. Cada arquivo é uma feature: declare `flake.modules.nixos.<nome>` e/ou `flake.modules.homeManager.<nome>`; nunca
   `imports = [ ./arquivo ]`. Sem `specialArgs`: `inputs`/`inventory` por closure,
   identidade do host em `config.host.*` (HM: `osConfig.host.*`).
3. Hosts listam suas features em `modules` e `homeModules`; o conteúdo próprio do host fica em `flake.modules.nixos.<hostname>`.
4. Segredos: só nomes de chaves; nunca `sops -d`, nunca segredo em `environment`.
5. Comentários no código só se extremamente necessários; prefira código autoexplicativo.
6. Antes de concluir: `just check` e commit atômico.

Leia `ai/AGENTS.md` antes de propor mudanças.

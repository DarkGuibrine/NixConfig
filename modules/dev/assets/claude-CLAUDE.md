# Regras globais (Claude Code)

## Contexto

- Resposta curta por padrão: sem preâmbulo, sem repetir o pedido. Detalhe só quando pedido.
- Shell: o hook do `rtk` reescreve comandos comuns (git, ls, grep/rg, find, gh, logs). Se a saída vier vazia, truncada ou estranha, repita com `rtk bypass <cmd>`.
- Saída grande (logs, JSON, build/test): processe com o MCP `context-mode` e traga só o resultado.
- Leitura cirúrgica: busque antes de abrir; use offset/limit em arquivos grandes.
- Nunca corte erros, evidências de teste ou achados de segurança para economizar token.

## Sistema

- Host NixOS com config em `/etc/nixos` (flake dendritic). Pacotes, serviços e configs de agentes são declarativos: proponha a mudança lá em vez de instalar à mão.
- Para pacotes e opções NixOS/Home Manager, consulte o MCP `nixos` antes de responder de memória.
- Documentação de bibliotecas: MCP `context7`.
- Memória compartilhada entre agentes: MCP `ai-memory` (serviço local em `127.0.0.1:49374`). Não crie outro banco ou vault.
- Obsidian: vault único em `~/Documentos/Obsidian Vault`. Não crie outro vault.
- Não crie arquivos soltos em `~/`; temporários vão para o scratchpad ou `mktemp`.

## Segurança

- Segredos: só nomes de chaves. Nunca `sops -d`, nunca ler `.env`, chaves SSH ou credenciais.
- Nada de `sudo`. Ações destrutivas (`rm -rf`, `git push --force`, `git reset --hard`) exigem confirmação.

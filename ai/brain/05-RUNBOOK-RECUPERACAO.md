# 05 · Runbook de Recuperação e Restore

Voltar ao [[00-INDEX]]. Contexto → [[01-ARQUITETURA-E-HOSTS]].

## Chaves que não podem ser perdidas

- `/etc/ssh/ssh_host_*` (Alfa e omega): é a identidade usada pelo `sops-nix` (`alfa_host`/`omega`) para decriptar os arquivos em `secrets/`. Sem elas os segredos ficam inacessíveis; guarde uma cópia offline criptografada dessas chaves.
- `/var/lib/sbctl` (Alfa): chaves do Secure Boot usadas para assinar kernels e `systemd-boot`. Sem elas, uma reinstalação/upgrade de kernel pode não dar boot com Secure Boot ativo.
- Chaves age dos administradores (`darkgui`, `u0_a369`, `gui_alfa` e afins): mantenha pelo menos uma cópia offline. Nunca versione chaves privadas no repositório.

## Reconstrução de host

1. **Alfa (`x86_64-linux`):** reinstale com o `nixos-anywhere`/instalador e aplique o flake; o kernel/initrd é assinado no `extraInstallCommands` do `systemd-boot`. Verifique `sbctl status` e `sbctl verify` após o primeiro boot.
2. **Omega (`aarch64-linux`):** recrie o disco via `disko` (`zroot` com os datasets de `hosts/omega`), restaure `/etc/ssh/ssh_host_*` e `/var/lib/rclone/rclone.conf` do backup offline, depois rode `just omega` do Alfa (build remoto nativo).
3. **Antes de qualquer troca:** `just check` local e `nix flake check --no-build --all-systems`; nunca aplique Alfa e omega no mesmo switch.
4. **Rede/DNS:** `dns-server` precisa subir antes dos containers NetBird (`After/Requires = dns-server.service`); mantenha `22/tcp` público no omega como acesso de emergência.

## Restore de dados (Restic/Backrest)

- Repositório Restic do omega: `rclone:proton:backups-restic`, diário às 05:00; snapshots inspecionáveis pelo **Backrest** em `https://backups.darkgui.com.br` (`wt0-only`).
- O repositório `proton-backups` é declarado em `hosts/omega/services/backrest.nix` via `BACKREST_EXTERNAL_CONFIG` (somente-leitura na UI; senha via `LoadCredential` de `vault_mirror/backup_passphrase`). Para mudar repo/planos, altere o Nix e faça `just omega`.
- **Pendente:** executar o primeiro restore drill e registrar data e resultado em [[04-ROADMAP-E-AUDITORIA]].
- Checklist mínimo do drill: listar snapshots → restaurar um arquivo pequeno do Vaultwarden para diretório temporário → comparar hash/conteúdo → restaurar dump de banco (PostgreSQL do OxiCloud/Miniflux/Atuin) em ambiente temporário → confirmar que o Restic continua o próximo ciclo agendado.
- `/var/lib/victoriametrics` e `/var/lib/victorialogs` ficam fora do Restic por volume/volatilidade (ADR); os dados de aplicação e configuração essencial estão no escopo.

## Segredos (sops)

- Nunca decripte ou copie valores para `ai/brain/` ou para o `/nix/store`.
- Para adicionar uma chave: declare o nome em `sops.secrets."..."` + `sops.templates`/`environmentFile`, cadastre o valor no arquivo do host e rode `sops updatekeys secrets/<host>.yaml` quando mudar destinatários.
- Se perder uma chave age administradora, remova-a do `.sops.yaml`, rode `sops updatekeys` e preserve o acesso de uma identidade de recovery.

## Pendências conhecidas

- Backup das chaves de host/Secure Boot ainda é manual (ver [[04-ROADMAP-E-AUDITORIA]]).
- `miniflux/admin_password` separada do `technitium/admin_password` ainda depende de cadastrar o novo segredo no sops.
- Chave age `key3` sem dono conhecido: identificar ou revogar.

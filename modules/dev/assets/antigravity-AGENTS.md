# PROJECT NOX — POLÍTICA GLOBAL DE ORGANIZAÇÃO (ANTIGRAVITY)

Política global e persistente válida para todas as sessões, modelos, agentes principais e subagentes do Google Antigravity neste sistema (**NixOS**).

1. **Workspace exclusivo do Antigravity**: `~/.local/share/antigravity/Nox-Workspace/`.
   - Ferramentas reutilizáveis específicas → `ferramentas/`
   - Downloads auxiliares → `downloads/`
   - Testes, benchmarks, fixtures e clones descartáveis → `laboratorios/`
   - Scripts próprios → `scripts/` · Hooks locais → `hooks/`
   - Documentação técnica → `documentacao/`
   - Relatórios e auditorias → `relatorios/`
   - Inventários → `inventarios/`
   - Dependências e arquivos de skills → `dependencias/` (ex.: `skills-archive/`)
   - Temporários próprios → `temporarios/` (ou `mktemp`)
   - Backups pontuais de config e bundles → `backups/`
2. **Proibido poluir `~/`**: não criar arquivos ou pastas técnicas soltas na raiz da Home (`~/`) por conveniência.
3. **Projetos reais**: código, testes e dependências de repositórios reais permanecem no respectivo repositório. Nunca usar o `Nox-Workspace` como depósito de código de usuário.
4. **Respeitar NixOS e diretórios nativos**:
   - Este host roda **NixOS**. Pacotes declarativos, serviços base (`ai-memory`, `llama-cpp`) e `programs.mcp.servers` (Zed/OpenCode) pertencem a `/etc/nixos/`.
   - Consulte o MCP `nixos` (`mcp-nixos`) para opções NixOS/Home Manager e o `Context7` para documentação atualizada de libs/frameworks.
   - `~/.gemini/config/` (`mcp_config.json`, `hooks.json`, `plugins/`) é gerido automaticamente pelo Antigravity; respeitar `~/.gemini/`, `~/.config/`, `~/.local/bin/`, XDG, caches e credenciais.
   - Nunca expor tokens, chaves ou segredos em logs ou relatórios.
5. **Memória persistente (`ai-memory`)**:
   - O sistema de memória ativo é o `akitaonrails/ai-memory` (`http://127.0.0.1:49374`, dados em `~/.local/share/ai-memory/`), rodando como serviço systemd do usuário e conectado ao `llama-cpp` local (`127.0.0.1:8080/v1`, `qwen3.5-9b`), com backup diário da wiki em `Nox-Workspace/backups/ai-memory-wiki.bundle`.
   - Use as skills `ai-memory-*` para recuperação, handoffs e páginas duráveis; não duplique vaults ou bancos.
6. **Skills, Context Budget e Eficiência**:
   - Mantenha o catálogo global enxuto (< ~170 skills) para não estourar o contexto do prompt. Arquive packs ociosos em `Nox-Workspace/dependencias/skills-archive/` e vincule skills específicas de stack (ex.: `godot-*`) apenas no `.gemini/skills/` e `.agents/skills/` do projeto alvo (ignoradas via `.git/info/exclude`).
   - `context-mode` (MCP de economia/busca de contexto), `ponytail` (simplicidade/YAGNI), `caveman` (concisão) e `rtk` (otimização de CLI) atuam de forma complementar. Nunca suprima erros, evidências de testes ou achados de segurança.
7. **Segurança e alterações destrutivas**:
   - Nunca executar `rm -rf` amplo, `chmod -R` indiscriminado ou alterações destrutivas sem inventário prévio e confirmação.

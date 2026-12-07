# Configuração do Zed (modelos locais via `llama-cpp`) e do
# `nox-extension-developer` (CLI + skill para projetos de extensão).
{
  flake.modules.homeManager.dev = _: {
    programs = {
      zed-editor = {
        enable = true;
        enableMcpIntegration = true;
        userSettings = {
          language_models.openai_compatible.llama-cpp-local = {
            api_url = "http://127.0.0.1:8080/v1";
            # Lista de modelos mantida como asset JSON para enxugar o módulo.
            available_models = builtins.fromJSON (builtins.readFile ./assets/zed-models.json);
          };
        };
      };

      nox-extension-developer = {
        enable = true;
        installCli = true;
        targets = {
          opencode = true;
          # Mantém ~/.gemini/config/ fora do Home Manager (AGENTS.md) e disponibiliza
          # a skill atualizada em skills-archive para symlink por projeto de extensão.
          extraPaths = [
            ".local/share/antigravity/Nox-Workspace/dependencias/skills-archive/nox-extension-developer"
          ];
        };
      };
    };
  };
}

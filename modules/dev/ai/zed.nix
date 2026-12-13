# Configuração do Zed (modelos locais derivados do catálogo SSOT `_models.nix`)
# e do `nox-extension-developer` (CLI + skill para projetos de extensão).
let
  models = import ./_models.nix;
in
{ inputs, ... }:
{
  flake.modules.homeManager.dev =
    { lib, ... }:
    {
      imports = [ inputs.nox-extension-developer.homeModules.default ];

      programs = {
        zed-editor = {
          enable = true;
          enableMcpIntegration = true;
          userSettings = {
            language_models.openai_compatible.llama-cpp-local = {
              api_url = models.apiBaseUrl;
              available_models = map (m: {
                name = m.preset.alias;
                display_name = m.displayName;
                max_tokens = if m.preset ? ctx-size then lib.toInt m.preset.ctx-size else models.defaultCtxSize;
              }) (builtins.filter (m: m.displayName != null) models.catalog);
            };
          };
        };

        nox-extension-developer = {
          enable = true;
          installCli = true;
          targets = {
            opencode = true;
            # Mantém ~/.gemini/config/ fora do Home Manager e disponibiliza a skill
            # atualizada em skills-archive para symlink por projeto de extensão.
            extraPaths = [
              ".local/share/antigravity/Nox-Workspace/dependencias/skills-archive/nox-extension-developer"
            ];
          };
        };
      };
    };
}

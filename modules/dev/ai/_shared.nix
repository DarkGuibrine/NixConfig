let
  skillsDir = ./assets/shared/skills;
  rulesDir = ./assets/shared/rules;
  catalogDir = ./assets/shared/catalog;
  ignoreTemplate = ./assets/shared/ignore/geminiignore;

  aiMemoryPort = 49374;
  aiMemoryUrl = "http://127.0.0.1:${toString aiMemoryPort}/mcp";
  aiMemoryBin = home: "${home}/.local/bin/ai-memory";
  context7Url = "https://mcp.context7.com/mcp";

  catalogSkillNames = [
    "accessibility-audit-wcag"
    "caveman-compress"
    "document-workflows"
    "find-skills"
    "modern-python-uv"
    "observability-and-instrumentation"
    "skill-creator"
    "spec-to-code-compliance"
    "webapp-testing-playwright"
  ];

  skillNames =
    lib:
    builtins.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir skillsDir))
    ++ catalogSkillNames;
in
{
  inherit
    skillsDir
    rulesDir
    catalogDir
    ignoreTemplate
    aiMemoryPort
    aiMemoryUrl
    aiMemoryBin
    context7Url
    skillNames
    ;

  skillsAttrset =
    lib:
    lib.genAttrs (skillNames lib) (
      name:
      if builtins.elem name catalogSkillNames then
        catalogDir + "/skills/${name}"
      else
        skillsDir + "/${name}"
    );

  mkToolGuard =
    pkgs:
    pkgs.writers.writePython3 "ai-tool-guard" {
      flakeIgnore = [ "E501" ];
    } (builtins.readFile ./assets/shared/tool-guard.py);
}

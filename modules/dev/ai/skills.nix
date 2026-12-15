# Gestão declarativa das Agent Skills: fontes upstream pinadas pelo tack,
# skills autorais em `./skills`, um único bundle materializado nos 4 alvos.
{ inputs, ... }:
{
  flake.modules.homeManager.dev =
    { ... }:
    {
      imports = [ inputs.agent-skills.homeManagerModules.default ];

      programs.agent-skills = {
        enable = true;

        sources = {
          custom.path = ./skills;

          addyosmani = {
            path = inputs.addyosmani_skills;
            subdir = "skills";
            filter.nameRegex = "^(accessibility-engineering|api-and-interface-design|code-review-and-quality|code-simplification|deprecation-and-migration|observability-and-instrumentation|performance-optimization|security-and-hardening)$";
          };

          superpowers = {
            path = inputs.superpowers_skills;
            subdir = "skills";
            filter.nameRegex = "^(brainstorming|systematic-debugging|test-driven-development|writing-plans)$";
          };

          ponytail = {
            path = inputs.ponytail_skills;
            subdir = "skills";
            filter.nameRegex = "^ponytail-audit$";
          };

          caveman = {
            path = inputs.caveman_skills;
            subdir = "skills";
            filter.nameRegex = "^caveman-compress$";
          };

          anthropic = {
            path = inputs.anthropic_skills;
            subdir = "skills";
            filter.nameRegex = "^(frontend-design|mcp-builder|skill-creator|webapp-testing)$";
          };

          vercel = {
            path = inputs.vercel_skills;
            subdir = "skills";
            filter.nameRegex = "^find-skills$";
          };

          vercelAgent = {
            path = inputs.vercel_agent_skills;
            subdir = "skills";
            filter.nameRegex = "^react-best-practices$";
          };
        };

        skills = {
          enable = [
            "database-and-sql"
            "deep-research-and-architecture"
            "document-workflows"
            "human-writing"
            "modern-python-uv"
            "spec-to-code-compliance"
            "subagent-orchestration"
            "verification-and-ship"
            "api-and-interface-design"
            "brainstorming"
            "code-review-and-quality"
            "frontend-design"
            "observability-and-instrumentation"
            "performance-optimization"
            "ponytail-audit"
            "systematic-debugging"
            "test-driven-development"
            "writing-plans"
          ];

          explicit = {
            "accessibility-audit-wcag" = {
              from = "addyosmani";
              path = "accessibility-engineering";
            };
            "caveman-compress" = {
              from = "caveman";
            };
            "code-simplifier" = {
              from = "addyosmani";
              path = "code-simplification";
            };
            "find-skills" = {
              from = "vercel";
            };
            "safe-migration-and-upgrade" = {
              from = "addyosmani";
              path = "deprecation-and-migration";
            };
            "security-auditor" = {
              from = "addyosmani";
              path = "security-and-hardening";
            };
            "skill-creator" = {
              from = "anthropic";
            };
            "webapp-testing-playwright" = {
              from = "anthropic";
              path = "webapp-testing";
            };
          };
        };

        targets = {
          agents = {
            enable = true;
            structure = "link";
            dest = ".agents/skills";
          };
          opencode = {
            enable = true;
            structure = "link";
            dest = ".config/opencode/skills";
          };
          claude = {
            enable = true;
            structure = "link";
            dest = ".claude/skills";
          };
          antigravity = {
            enable = true;
            structure = "link";
            dest = ".gemini/config/skills";
          };
        };
      };
    };
}

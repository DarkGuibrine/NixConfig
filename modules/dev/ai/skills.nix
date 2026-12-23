# Gestão declarativa das Agent Skills: fontes upstream pinadas pelo tack,
# skills compostas autorais em `./skills`, um bundle materializado nos 4 alvos.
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

          affaan = {
            path = inputs.affaan_skills;
            subdir = "skills";
            filter.nameRegex = "^(database-migrations|postgres-patterns|rust-patterns)$";
          };

          superpowers = {
            path = inputs.superpowers_skills;
            subdir = "skills";
            filter.nameRegex = "^(brainstorming|dispatching-parallel-agents|finishing-a-development-branch|receiving-code-review|requesting-code-review|subagent-driven-development|systematic-debugging|test-driven-development|verification-before-completion|writing-plans)$";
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
            filter.nameRegex = "^(docx|frontend-design|pdf|skill-creator|webapp-testing|xlsx)$";
          };

          trailofbitsPython = {
            path = inputs.trailofbits_skills;
            subdir = "plugins/modern-python/skills";
            filter.nameRegex = "^modern-python$";
          };

          trailofbitsSpec = {
            path = inputs.trailofbits_skills;
            subdir = "plugins/spec-to-code-compliance/skills";
            filter.nameRegex = "^spec-to-code-compliance$";
          };

          mattpocock = {
            path = inputs.mattpocock_skills;
            subdir = "skills/engineering";
            filter.nameRegex = "^domain-modeling$";
          };

          gemini = {
            path = inputs.google_gemini_skills;
            subdir = "skills";
            filter.nameRegex = "^gemini-api-dev$";
          };

          "stop-slop".path = inputs.stop_slop;

          humanizer.path = inputs.humanizer;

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
            "deep-research-and-architecture"
            "nextjs-cache-and-app-router"
            "subagent-orchestration"
            "verification-and-ship"
            "api-and-interface-design"
            "brainstorming"
            "code-review-and-quality"
            "database-migrations"
            "dispatching-parallel-agents"
            "docx"
            "domain-modeling"
            "finishing-a-development-branch"
            "frontend-design"
            "gemini-api-dev"
            "humanizer"
            "observability-and-instrumentation"
            "pdf"
            "performance-optimization"
            "ponytail-audit"
            "postgres-patterns"
            "react-best-practices"
            "receiving-code-review"
            "requesting-code-review"
            "rust-patterns"
            "stop-slop"
            "subagent-driven-development"
            "systematic-debugging"
            "test-driven-development"
            "verification-before-completion"
            "writing-plans"
            "xlsx"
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
            "modern-python-uv" = {
              from = "trailofbitsPython";
              path = "modern-python";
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
            "spec-to-code-compliance" = {
              from = "trailofbitsSpec";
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

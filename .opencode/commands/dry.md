---
description: Dry-build do host Alfa sem ativar
---
Rode `nix build .#nixosConfigurations.Alfa.config.system.build.toplevel --dry-run --no-link` e resuma o que seria construído/baixado, sem executar switch.

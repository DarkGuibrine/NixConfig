---
description: Avalia a configuração Nix do host atual
---
Rode `nix eval .#nixosConfigurations.Alfa.config.system.build.toplevel.drvPath` (ou o host pedido em $ARGUMENTS) e reporte o path/erro exato. Não faça switch.

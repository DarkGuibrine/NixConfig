# NÃO EDITE À MÃO. Os inputs vivem em `.tack/pins.toml` + `.tack/pins.lock.json`.
# Atualize com `tack update` (ou `tack add/rm/look`); o evaluator é `.tack/default.nix`.
{
  description = "NixConfig - Desktop Alfa + VPS omega";

  outputs =
    { self, ... }@args:
    let
      pins = (import ./.tack) { overrides = args.tackOverrides or { }; };
      # flake-parts exige o `self` junto dos inputs do flake.
      inputs = pins // {
        inherit self;
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        (inputs.import-tree ./modules)
        (inputs.import-tree ./hosts)
      ];
    };
}

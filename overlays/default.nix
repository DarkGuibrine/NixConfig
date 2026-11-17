{ inputs }:
final: _prev:
(import ../pkgs final)
// {
  latencydevil = inputs.latencydevil.packages.${final.stdenv.hostPlatform.system}.default;
  optiscaler-client = inputs.optiscaler-client.packages.${final.stdenv.hostPlatform.system}.default;
}

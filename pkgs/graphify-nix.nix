{
  lib,
  graphify,
  python3,
  writeShellApplication,
}:
let
  inherit (lib) getExe;
in
writeShellApplication {
  name = "graphify-nix";

  runtimeInputs = [
    python3
    graphify
  ];

  text = ''
    root="''${1:-$PWD}"

    if [ ! -f "$root/flake.nix" ]; then
      echo "graphify-nix: '$root' não contém flake.nix" >&2
      exit 2
    fi

    python3 ${../ai/graphify-nix.py} "$root"

    # Reclusteriza e regenera GRAPH_REPORT.md/HTML a partir do graph.json.
    # `PYTHONHASHSEED=0` evita o re-exec interno do graphify (que perde o
    # bootstrap de sys.path do wrapper do nixpkgs) e fixa o resultado do
    # clustering entre execuções.
    # (GRAPHIFY_NIX_CLUSTER=0 pula essa etapa em execuções de depuração.)
    if [ "''${GRAPHIFY_NIX_CLUSTER:-1}" = "1" ]; then
      PYTHONHASHSEED=0 ${getExe graphify} cluster-only "$root"
    fi
  '';

  meta = {
    description = "Indexador estrutural Nix (imports, opções, hosts, serviços) para o Graphify";
    homepage = "https://github.com/Graphify-Labs/graphify";
    license = lib.licenses.mit;
    mainProgram = "graphify-nix";
  };
}

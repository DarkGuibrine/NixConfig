# Pacotes próprios: cada `pkgs/<nome>.nix` vira `pkgs.<nome>` (descoberta automática),
# exposto como `packages.<system>.<nome>` e no overlay usado pelos hosts.
{ inputs, lib, ... }:
let
  localPackages =
    pkgs:
    lib.packagesFromDirectoryRecursive {
      inherit (pkgs) callPackage;
      directory = ../../pkgs;
    };
in
{
  flake.overlays.default =
    final: prev:
    let
      shadercSources = final.runCommand "llama-cpp-shaderc-sources" { } ''
        cp -r --no-preserve=mode ${final.shaderc.src} $out
        ln -s ${final.glslang.src} $out/third_party/glslang
        ln -s ${final.spirv-tools.src} $out/third_party/spirv-tools
        ln -s ${final.spirv-headers.src} $out/third_party/spirv-headers
      '';
    in
    localPackages final
    // inputs.mcp-nixos.overlays.default final prev
    // {
      latencydevil = inputs.latencydevil.packages.${final.stdenv.hostPlatform.system}.default;
      optiscaler-client = inputs.optiscaler-client.packages.${final.stdenv.hostPlatform.system}.default;
      llama-cpp = prev.llama-cpp.overrideAttrs (
        old:
        let
          vulkan = builtins.any (flag: lib.hasInfix "GGML_VULKAN:BOOL=TRUE" flag) (old.cmakeFlags or [ ]);
        in
        {
          nativeBuildInputs = old.nativeBuildInputs ++ lib.optionals vulkan [ final.python3 ];
          cmakeFlags =
            old.cmakeFlags
            ++ lib.optionals vulkan [
              (lib.cmakeFeature "GGML_VULKAN_SHADERC_SOURCE_DIR" shadercSources.outPath)
            ];
        }
      );
    };

  perSystem =
    { pkgs, ... }:
    {
      packages = localPackages pkgs;
    };
}

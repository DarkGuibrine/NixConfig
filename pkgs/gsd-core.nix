# GSD (get-shit-done) Core: skills, agents, hooks e o plugin/MCP do OpenCode.
# Empacotado do tarball npm para o runtime do OpenCode não baixar via `npx -y` a
# cada sessão. O adapter CommonJS só usa módulos nativos do Node.
{
  stdenv,
  fetchurl,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "gsd-core";
  version = "1.22.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@opengsd/gsd-core/-/gsd-core-${finalAttrs.version}.tgz";
    hash = "sha256-ODflW8VXaooiKC4NIzFadABnLldvzGKCUj1WamVaZzk=";
  };

  # O tarball npm desempacota em `package/`.
  sourceRoot = "package";

  dontBuild = true;
  dontConfigure = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -a . $out/
    runHook postInstall
  '';

  meta = {
    description = "GSD Core meta-prompting and spec-driven development system for AI coding agents";
    homepage = "https://github.com/get-shit-done/gsd-core";
    license = "MIT";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})

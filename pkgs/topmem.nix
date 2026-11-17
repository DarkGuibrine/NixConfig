{
  fetchurl,
  lua,
  makeWrapper,
  runCommand,
}:
let
  luaEnv = lua.withPackages (ps: [ ps.luv ]);
in
runCommand "topmem"
  {
    nativeBuildInputs = [ makeWrapper ];
    meta = {
      description = "Monitor rápido de memória, swap e KSM por processo (CachyOS)";
      mainProgram = "topmem";
    };
  }
  ''
    mkdir -p $out/bin
    cp ${
      fetchurl {
        url = "https://raw.githubusercontent.com/CachyOS/CachyOS-settings/4bcb3e3bf8a0c6763dbd935d14430c60d7ff5a37/usr/bin/topmem";
        hash = "sha256-kcFZs1+JJ1hGaV9seczFWcM/gXABL/psMLa1nzdID/Y=";
      }
    } $out/bin/topmem
    chmod +x $out/bin/topmem
    PATH="${luaEnv}/bin:$PATH" patchShebangs $out/bin/topmem
  ''

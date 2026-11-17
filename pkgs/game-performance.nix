{
  gnugrep,
  lib,
  power-profiles-daemon,
  systemd,
  writeShellScriptBin,
}:
writeShellScriptBin "game-performance" ''
  PATH="${
    lib.makeBinPath [
      power-profiles-daemon
      systemd
      gnugrep
    ]
  }:$PATH"
  if ! command -v powerprofilesctl &>/dev/null; then
      echo "Error: powerprofilesctl not found" >&2
      exit 1
  fi
  if ! powerprofilesctl list | grep -q 'performance:'; then
      exec "$@"
  fi
  if [ -n "$GAME_PERFORMANCE_SCREENSAVER_ON" ]; then
      exec powerprofilesctl launch -p performance \
          -r "Launched with CachyOS game-performance utility" -- "$@"
  else
      exec systemd-inhibit --why "CachyOS game-performance is running" powerprofilesctl launch \
          -p performance -r "Launched with CachyOS game-performance utility" -- "$@"
  fi
''

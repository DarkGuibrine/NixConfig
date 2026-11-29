{
  gnugrep,
  power-profiles-daemon,
  systemd,
  writeShellApplication,
}:
writeShellApplication {
  name = "game-performance";
  runtimeInputs = [
    power-profiles-daemon
    systemd
    gnugrep
  ];
  text = ''
    if ! command -v powerprofilesctl >/dev/null 2>&1; then
      echo "Error: powerprofilesctl not found" >&2
      exit 1
    fi
    if ! powerprofilesctl list | grep -q 'performance:'; then
      exec "$@"
    fi
    if [ -n "''${GAME_PERFORMANCE_SCREENSAVER_ON:-}" ]; then
      exec powerprofilesctl launch -p performance \
        -r "Launched with CachyOS game-performance utility" -- "$@"
    else
      exec systemd-inhibit --why "CachyOS game-performance is running" powerprofilesctl launch \
        -p performance -r "Launched with CachyOS game-performance utility" -- "$@"
    fi
  '';
}

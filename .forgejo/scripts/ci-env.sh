# shellcheck shell=bash
runner_home="${HOME:-/var/lib/forgejo-runner/omega}"
tmp_root="${TMPDIR:-/tmp}"

find "$tmp_root" -maxdepth 1 -type d -name 'forgejo-ci-home.*' -mmin +180 \
  -exec rm -rf {} + 2>/dev/null || true

CI_HOME=$(mktemp -d "$tmp_root/forgejo-ci-home.XXXXXX")
export HOME="$CI_HOME"

# O cache gitv3 da avaliação passa de 2 GiB; /tmp é tmpfs no runner, então fica no disco do StateDirectory.
export XDG_CACHE_HOME="${runner_home}/.cache"
mkdir -p "$XDG_CACHE_HOME"

cat > "$CI_HOME/askpass.sh" <<'EOF'
#!/bin/sh
case "$1" in
  *Username*) printf 'oauth2\n' ;;
  *) printf '%s\n' "${GITHUB_TOKEN:?GITHUB_TOKEN ausente}" ;;
esac
EOF
chmod 700 "$CI_HOME/askpass.sh"
export GIT_ASKPASS="$CI_HOME/askpass.sh"
export GIT_TERMINAL_PROMPT=0

{
  printf 'HOME=%s\n' "$CI_HOME"
  printf 'XDG_CACHE_HOME=%s\n' "$XDG_CACHE_HOME"
  printf 'GIT_ASKPASS=%s\n' "$GIT_ASKPASS"
  printf 'GIT_TERMINAL_PROMPT=0\n'
} >> "$GITHUB_ENV"

#!/usr/bin/env bash
# Purpose: prove what a process started by `agent` can and cannot reach.
# Responsibilities: plant fake secrets, probe from inside the sandbox, clean up.
# Rationale: the sandbox fails silently (a missed path is just readable), so
#   every hidden thing needs a check that would go red if it became visible.
#
# Usage: tests/agent-sandbox.sh [path-to-agent]
set -uo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
agent=${1:-$here/dot_local/bin/executable_agent}
home=$(readlink -f "$HOME")
work=$(mktemp -d "$home/tmp/agent-test.XXXXXX")
scope="agent-test-$$"
fails=0

cleanup() {
  secret-tool clear scope "$scope" name K 2>/dev/null
  rm -rf "$work"
}
trap cleanup EXIT

inside() { bash "$agent" bash -c "$1" 2>&1; }
check() { # name, expected, actual
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1 — expected [$2], got [$3]"; fails=$((fails + 1)); fi
}
hidden() { # a socket, or any non-empty file at or below the path, counts as visible
  check "hidden: $1" no "$(inside "{ [ -S $1 ] || [ -n \"\$(find $1 -type f -size +0 2>/dev/null | head -1)\" ]; } && echo yes || echo no")"
}

[ -f "$agent" ] || { echo "FAIL  no agent script at $agent"; exit 1; }
cd "$work" || exit 1

# --- secrets that must be out of reach
# shellcheck disable=SC2088 # the tilde is meant to expand inside the sandbox
for p in '~/.ssh/id_ak' '~/.ssh/id_oracle' '~/.config/alfa/secrets.env' \
  '~/.config/bogart/notify.env' '~/.config/catitas/hourly.env' \
  '~/.config/nushell/private.nu' '~/.config/chezmoi/chezmoi.toml' '~/.bashrc' \
  '~/.npmrc' '~/.cargo/credentials.toml' '~/.kaggle/kaggle.json' '~/.oci/config' \
  '~/.claude/.credentials.json' '~/.codex/auth.json' \
  '~/.omp/auth-broker.token' '~/.local/share/keyrings/login.keyring' \
  '~/.config/gh/hosts.yml' '~/.docker/config.json' '~/.dotnet/corefx' \
  '/run/docker.sock' '/run/user/1000/bus' '/mnt/jetson'; do hidden "$p"; done

# pi writes its own login file in the sandbox home, so check it holds no logins
check "pi has no logins of its own" 0 "$(inside 'cat ~/.pi/agent/auth.json 2>/dev/null || echo {}' | jq length)"
echo 'K=fake-dotenv' > .env
echo '{"k":"fake"}' > client_secret_test.json
check "project .env reads as empty" "" "$(inside 'cat .env client_secret_test.json')"

printf 'fake-keyring' | secret-tool store --label="$scope" scope "$scope" name K
check "test secret is in the keyring" fake-keyring "$(secret-tool lookup scope "$scope" name K)"
check "keyring unreachable" "" "$(inside "secret-tool lookup scope $scope name K 2>/dev/null")"

export FAKE_API_KEY=fake-env
check "exported env var not inherited" "" "$(inside 'echo "${FAKE_API_KEY:-}"')"
check "env var not in any /proc environ" 0 \
  "$(inside 'cat /proc/[0-9]*/environ 2>/dev/null | tr "\0" "\n" | grep -c ^FAKE_API_KEY=')"
unset FAKE_API_KEY

check "masks cannot be unmounted from a nested namespace" "" \
  "$(inside 'unshare -Urm sh -c "umount $PWD/.env; cat $PWD/.env" 2>/dev/null')"
check "X11 unreachable" no "$(inside 'DISPLAY=:0 timeout 5 xset q >/dev/null 2>&1 && echo yes || echo no')"

# --- things the workflow needs
check "cwd kept" "$work" "$(inside 'pwd -P')"
check "other repos visible" yes "$(inside '[ -d ~/para/areas/dev/gh/charly ] && [ -d ~/para/areas/dev/gh/ak/dotfiles ] && echo yes')"
check "project writable" hi "$(inside 'echo hi > f && cat f')"
check "exit code passed through" 7 "$(bash "$agent" bash -c 'exit 7' >/dev/null 2>&1; echo $?)"
check "git commit works" ok "$(inside 'git init -q r && cd r && echo x > x && git add x && git -c core.hooksPath=/dev/null -c user.name=t -c user.email=t@t commit -qm t && echo ok')"
check "toolchains on PATH" yes "$(inside 'cargo --version >/dev/null && bun --version >/dev/null && go version >/dev/null && uv --version >/dev/null && echo yes')"
check "push check names the finding" 1 "$(inside 'git init -q --bare p.git; git init -q p; cd p; git remote add origin ../p.git
  echo "KGAT_$(head -c16 /dev/urandom | od -An -tx1 | tr -d " \n")" > k; git add k
  git -c core.hooksPath=/dev/null -c user.name=t -c user.email=t@t commit -qm k; git push origin HEAD:main 2>&1' | grep -c 'kaggle-token  k:1')"
check "ssh keys usable through ssh-agent" yes "$(inside '[ "$(ssh-add -l | grep -c SHA256)" -ge 13 ] && echo yes')"
check "ssh config accepted" 193.122.128.8 "$(inside "ssh -G oracle-stream 2>/dev/null | awk '/^hostname /{print \$2}'")"
check "refuses a hidden working directory" 1 "$(cd "$home/.config/alfa" && bash "$agent" true >/dev/null 2>&1; echo $?)"

echo; [ "$fails" -eq 0 ] && echo "all passed" || echo "$fails failed"
exit "$((fails > 0))"

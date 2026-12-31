#!/usr/bin/env bash
# Purpose: prove that `git push` refuses commits containing a secret.
# Responsibilities: push from throwaway repos to a local remote, both for clean
#   work and for every key type used on this machine; clean up.
# Rationale: fake keys are generated at run time, so this public file holds
#   nothing that looks like one.
#
# Usage: tests/git-push-scan.sh   (uses the repo's script and rules)
set -uo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fails=0
check() {
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1 — expected [$2], got [$3]"; fails=$((fails + 1)); fi
}
rnd() { LC_ALL=C tr -dc "$1" </dev/urandom | head -c "$2"; }

export GIT_CONFIG_GLOBAL=$work/gitconfig GIT_CONFIG_NOSYSTEM=1
export GIT_PUSH_SCAN_RULES=$here/dot_config/gitleaks/rules.toml
git config --global user.name t
git config --global user.email t@example.com
git config --global init.defaultBranch main
git config --global hook.secret-scan.event pre-push
git config --global hook.secret-scan.command "bash $here/dot_local/bin/executable_git-push-scan"

fresh() { # a repo with one clean commit already pushed
  cd "$work" || exit 1 # never delete the folder we are standing in
  rm -rf "$work/r" "$work/w"
  git init -q --bare "$work/r"; git init -q "$work/w"; cd "$work/w" || exit 1
  git remote add origin "$work/r"
  echo hello > a; git add a; git commit -qm one; git push -q origin main 2>/dev/null
}
put() { printf '%s\n' "$1" > "${2:-a}"; git add -A; git commit -qm "${3:-change}"; }
push() { git push "$@" >"$work/out" 2>&1 && echo pushed || echo blocked; }
kaggle() { echo "KGAT_$(rnd 0-9a-f 32)"; }

fresh; put "more text"
check "clean push" pushed "$(push origin main)"

fresh; put "x $(kaggle)"; put "gone"
check "secret removed in a later commit" blocked "$(push origin main)"
check "message names the rule" 1 "$(grep -c 'kaggle' "$work/out")"
check "message never shows the secret" 0 "$(grep -c 'KGAT_' "$work/out")"

fresh; git switch -qc topic; put "x $(kaggle)"
check "secret on a new branch" blocked "$(push origin topic)"

fresh; put "x $(kaggle)"; git tag -a v1 -m v1; git reset -q --hard HEAD~1
check "secret reachable only from a tag" blocked "$(push origin v1)"

fresh; put "x $(kaggle)"
check "push to a URL instead of a remote name" blocked "$(push "$work/r" main)"

# someone else moved the remote: its commit is unknown here
fresh; git clone -q "$work/r" "$work/other"; (cd "$work/other" && put other && git push -q --no-verify origin main 2>/dev/null)
put "x $(kaggle)"
check "force push over an unknown remote commit" blocked "$(push --force origin main)"
rm -rf "$work/other"

fresh; mkdir hooks; printf '#!/bin/sh\nexit 0\n' > hooks/pre-push; chmod +x hooks/pre-push; git config core.hooksPath hooks
put "x $(kaggle)"
check "repo with its own hooks folder" blocked "$(push origin main)"

fresh; git push -q origin main:old 2>/dev/null
check "deleting a branch" pushed "$(push origin --delete old)"

fresh; put "x $(kaggle) gitleaks:allow"
check "line marked gitleaks:allow" pushed "$(push origin main)"

fresh; put "more"; check "scanner missing means blocked" blocked "$(GITLEAKS=/nonexistent push origin main)"

# --- every key type in use here, bare in a log line
b='A-Za-z0-9'
while read -r name value; do
  fresh; put "log output: $value and more text"
  check "key type: $name" blocked "$(push origin main)"
done <<EOF
kaggle $(kaggle)
typesafe apikey_$(rnd a-z0-9 99)
openrouter sk-or-v1-$(rnd 0-9a-f 64)
deepseek sk-$(rnd a-z0-9 32)
qwen sk-sp-$(rnd $b 108)
minimax sk-cp-$(rnd $b 119)
anthropic sk-ant-oat01-$(rnd $b 95)
opencode oc_sk_$(rnd $b 45)
mistral mstrl_$(rnd $b 39)
huggingface hf_$(rnd a-zA-Z 34)
zai $(rnd 0-9a-f 32).$(rnd $b 16)
google-client GOCSPX-$(rnd $b 28)
npm npm_$(rnd $b 36)
crates cio$(rnd $b 32)
alfa-pi pi_$(rnd 0-9a-f 48)
github ghp_$(rnd $b 36)
EOF

# --- keys with no recognisable shape are caught by the name they are given
for line in "ALFA_CLI_TOKEN=$(rnd 0-9a-f 64)" "export X_API_KEY=\"$(rnd $b 40)\"" "SMTP_PASSWORD='$(rnd "$b&]_" 20)'"; do
  fresh; put "$line"; check "named: ${line%%=*}" blocked "$(push origin main)"
done

# --- ordinary content that must not be blocked
fresh; put "{\"sha256\": \"$(rnd 0-9a-f 64)\", \"content_key\": \"$(rnd 0-9a-f 40)\", \"id\": \"$(rnd 0-9a-f 32)\"}"
check "hashes and ids" pushed "$(push origin main)"
fresh; put 'API_KEY=${API_KEY}
API_TOKEN="{{ .service.api_key }}"
export GH_TOKEN=$(gh auth token)
OPENAI_API_KEY=your-api-key-goes-here
MAX_TOKENS=1234567890123456789'
check "placeholders and references" pushed "$(push origin main)"
fresh; put "CLOUDFLARE_API_TOKEN=
CLOUDFLARE_ZONE_ID=$(rnd 0-9a-f 32)"
check "empty secret followed by an id" pushed "$(push origin main)"

echo; [ "$fails" -eq 0 ] && echo "all passed" || echo "$fails failed"
exit "$((fails > 0))"

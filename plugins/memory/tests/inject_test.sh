#!/usr/bin/env bash
# Plain-bash tests for the memory plugin's hook. No framework.
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
PLUGIN_DIR="$(cd "$SCRIPT_DIR/.." >/dev/null 2>&1 && pwd)"
INJECT="$PLUGIN_DIR/scripts/inject.sh"
MEMORY_PATH_SH="$PLUGIN_DIR/scripts/memory-path.sh"

fail=0
pass() { echo "ok - $1"; }
bad() { echo "FAIL - $1"; fail=1; }

run_tmp_test() {
  # Runs $1 (a function) with HOME pointed at a fresh temp dir, cleaning up
  # after. Deliberately not a subshell, so bad()'s effect on $fail survives.
  local fn="$1"
  local tmp old_home
  tmp="$(mktemp -d)"
  old_home="$HOME"
  export HOME="$tmp"
  "$fn"
  export HOME="$old_home"
  rm -rf "$tmp"
}

# --- test 1: valid JSON output, event name echoed back -------------------
test_basic_output() {
  local repo="$HOME/repo1"
  mkdir -p "$repo"
  git -C "$repo" init -q
  git -C "$repo" remote add origin https://github.com/acme/widgets.git

  local mem_path
  mem_path="$("$MEMORY_PATH_SH" "$repo")"
  mkdir -p "$(dirname "$mem_path")"
  printf '%s\n' "- tests need -race" > "$mem_path"

  local out
  out="$(printf '{"session_id":"s1","cwd":"%s","hook_event_name":"UserPromptSubmit"}' "$repo" | "$INJECT")"

  if [[ -z "$out" ]]; then
    bad "basic output: expected non-empty output"
    return
  fi
  if ! printf '%s' "$out" | jq -e '.hookSpecificOutput.additionalContext' >/dev/null 2>&1; then
    bad "basic output: not valid JSON with additionalContext"
    return
  fi
  local event
  event="$(printf '%s' "$out" | jq -r '.hookSpecificOutput.hookEventName')"
  if [[ "$event" != "UserPromptSubmit" ]]; then
    bad "basic output: event name not echoed back (got '$event')"
    return
  fi
  pass "basic output is valid JSON with the event echoed back"
}

# --- test 2: once per session ---------------------------------------------
test_once_per_session() {
  local repo="$HOME/repo2"
  mkdir -p "$repo"
  git -C "$repo" init -q
  git -C "$repo" remote add origin https://github.com/acme/once.git

  local mem_path
  mem_path="$("$MEMORY_PATH_SH" "$repo")"
  mkdir -p "$(dirname "$mem_path")"
  printf '%s\n' "- some fact" > "$mem_path"

  local out1 out2 out3
  out1="$(printf '{"session_id":"same","cwd":"%s"}' "$repo" | "$INJECT")"
  out2="$(printf '{"session_id":"same","cwd":"%s"}' "$repo" | "$INJECT")"
  out3="$(printf '{"session_id":"different","cwd":"%s"}' "$repo" | "$INJECT")"

  if [[ -z "$out1" ]]; then
    bad "once per session: first call should print"
    return
  fi
  if [[ -n "$out2" ]]; then
    bad "once per session: second call with the same session_id should be silent"
    return
  fi
  if [[ -z "$out3" ]]; then
    bad "once per session: a new session_id should print again"
    return
  fi
  pass "once-per-session dedup works, a new session_id prints again"
}

# --- test 3: 1 MB file caps to <= 9 KB with a truncation note -------------
test_cap() {
  local repo="$HOME/repo3"
  mkdir -p "$repo"
  git -C "$repo" init -q
  git -C "$repo" remote add origin https://github.com/acme/big.git

  local mem_path
  mem_path="$("$MEMORY_PATH_SH" "$repo")"
  mkdir -p "$(dirname "$mem_path")"
  # ~1 MB: many short lines, none of which look like secrets.
  for i in $(seq 1 20000); do
    printf -- '- lesson number %d, nothing secret here\n' "$i"
  done > "$mem_path"

  local out ctx bytes
  out="$(printf '{"session_id":"cap1","cwd":"%s"}' "$repo" | "$INJECT")"
  ctx="$(printf '%s' "$out" | jq -r '.hookSpecificOutput.additionalContext')"
  bytes="$(printf '%s' "$ctx" | wc -c | tr -d ' ')"

  if (( bytes > 9216 )); then
    bad "cap: additionalContext is $bytes bytes, expected <= 9 KB"
    return
  fi
  if ! printf '%s' "$ctx" | grep -q 'memory truncated'; then
    bad "cap: expected a truncation note"
    return
  fi
  pass "a 1 MB MEMORY.md caps to <= 9 KB with a truncation note"
}

# --- test 4: secrets dropped, normal lines kept ----------------------------
test_secrets() {
  local repo="$HOME/repo4"
  mkdir -p "$repo"
  git -C "$repo" init -q
  git -C "$repo" remote add origin https://github.com/acme/secrets.git

  local mem_path
  mem_path="$("$MEMORY_PATH_SH" "$repo")"
  mkdir -p "$(dirname "$mem_path")"
  cat > "$mem_path" <<'EOF'
- tests need -race
- token: ghp_abcdefghijklmnopqrstuvwxyz0123456789
- aws key AKIAABCDEFGHIJKLMNOP
- password=supersecretvalue
- run `make build` before committing
EOF

  local out ctx
  out="$(printf '{"session_id":"sec1","cwd":"%s"}' "$repo" | "$INJECT")"
  ctx="$(printf '%s' "$out" | jq -r '.hookSpecificOutput.additionalContext')"

  if printf '%s' "$ctx" | grep -q 'ghp_'; then
    bad "secrets: a ghp_ token leaked into the context"
    return
  fi
  if printf '%s' "$ctx" | grep -q 'AKIA'; then
    bad "secrets: an AKIA key leaked into the context"
    return
  fi
  if printf '%s' "$ctx" | grep -qi 'password='; then
    bad "secrets: a password= line leaked into the context"
    return
  fi
  if ! printf '%s' "$ctx" | grep -q 'tests need -race'; then
    bad "secrets: a normal line was dropped"
    return
  fi
  if ! printf '%s' "$ctx" | grep -q 'make build'; then
    bad "secrets: a normal line was dropped"
    return
  fi
  pass "secret-looking lines are dropped, normal lines are kept"
}

# --- test 5: two repos, two paths; a subfolder resolves the same -----------
test_two_repos_and_subfolder() {
  local repoA="$HOME/a" repoB="$HOME/b"
  mkdir -p "$repoA/sub/deeper" "$repoB"
  git -C "$repoA" init -q
  git -C "$repoA" remote add origin https://github.com/acme/repo-a.git
  git -C "$repoB" init -q
  git -C "$repoB" remote add origin https://github.com/acme/repo-b.git

  local pathA pathB pathSub
  pathA="$("$MEMORY_PATH_SH" "$repoA")"
  pathB="$("$MEMORY_PATH_SH" "$repoB")"
  pathSub="$("$MEMORY_PATH_SH" "$repoA/sub/deeper")"

  if [[ "$pathA" == "$pathB" ]]; then
    bad "two repos: different remotes resolved to the same path"
    return
  fi
  if [[ "$pathA" != "$pathSub" ]]; then
    bad "subfolder: expected '$pathSub' to equal the repo root's '$pathA'"
    return
  fi
  pass "different remotes get different paths, a subfolder matches its repo"
}

# --- test 7: ssh and https forms share the key Bit and Bit Cloud use --------
test_key_matches_cloud() {
  local repo="$HOME/repo7" got
  mkdir -p "$repo"
  git -C "$repo" init -q
  for remote in git@github.com:Marbit-io/App.git https://github.com/marbit-io/app/; do
    git -C "$repo" remote remove origin 2>/dev/null
    git -C "$repo" remote add origin "$remote"
    got="$("$MEMORY_PATH_SH" "$repo")"
    if [[ "$got" != "$HOME/.bit/memory/github.com-marbit-io-app/MEMORY.md" ]]; then
      bad "key: $remote resolved to '$got'"
      return
    fi
  done
  pass "ssh and https remotes share one lowercased key"
}

# --- test 6: missing file is silent, exits 0 -------------------------------
test_missing_file() {
  local repo="$HOME/repo6"
  mkdir -p "$repo"
  git -C "$repo" init -q
  git -C "$repo" remote add origin https://github.com/acme/missing.git

  local out rc
  out="$(printf '{"session_id":"miss1","cwd":"%s"}' "$repo" | "$INJECT")"
  rc=$?

  if [[ -n "$out" ]]; then
    bad "missing file: expected no output"
    return
  fi
  if [[ "$rc" -ne 0 ]]; then
    bad "missing file: expected exit 0, got $rc"
    return
  fi
  pass "a missing memory file prints nothing and exits 0"
}

run_tmp_test test_basic_output
run_tmp_test test_once_per_session
run_tmp_test test_cap
run_tmp_test test_secrets
run_tmp_test test_two_repos_and_subfolder
run_tmp_test test_missing_file
run_tmp_test test_key_matches_cloud

if [[ "$fail" -ne 0 ]]; then
  echo "some tests failed"
  exit 1
fi
echo "all tests passed"

#!/usr/bin/env bash
. tests/lib.sh

# Runs the hook. Sets OUT to its output and fails the test on any status but 0.
hook() {
  OUT=$("${BASH:-bash}" "$REPO/scripts/session-start" "$@")
  assert_eq "status $?" "status 0"
}

write_path() {
  mkdir -p "$HOME/.memory-vault"
  printf '%s\n' "$1" > "$HOME/.memory-vault/path"
}

# Makes a vault folder in a fresh home and points the path file at it. Sets VAULT.
new_vault() {
  new_home
  VAULT="$HOME/${1:-memory}"
  mkdir -p "$VAULT"
  write_path "$VAULT"
}

assert_one_line() {
  case "$OUT" in *$'\n'*) fail "expected one line, got [$OUT]" ;; esac
}

# Prints <count> copies of <text>.
repeat() {
  local i
  for ((i = 0; i < $2; i++)); do printf '%s' "$1"; done
}

no_path_file() {
  new_home
  hook
  assert_contains "$OUT" "no vault is set up"
  assert_contains "$OUT" "setup"
  assert_one_line
}

empty_path_file() {
  new_home
  write_path ""
  hook
  assert_contains "$OUT" "no vault is set up"
  assert_one_line
}

vault_missing() {
  new_home
  write_path "$HOME/nowhere"
  hook
  assert_contains "$OUT" "$HOME/nowhere"
  assert_contains "$OUT" "was not found"
  assert_one_line
}

rules_missing() {
  new_vault
  hook
  assert_contains "$OUT" "was not found"
  assert_one_line
}

normal() {
  new_vault
  printf '# Rules\nRead index.md\n' > "$VAULT/AGENTS.md"
  hook
  assert_contains "$OUT" "the vault is at $VAULT."
  assert_contains "$OUT" $'\n\n# Rules\nRead index.md'
}

at_limit() {
  new_vault
  { repeat x 7996; printf LAST; } > "$VAULT/AGENTS.md"
  hook
  assert_contains "$OUT" "xLAST"
}

over_limit() {
  new_vault
  { printf FIRST; repeat x 7996; } > "$VAULT/AGENTS.md"
  hook
  assert_contains "$OUT" "$VAULT/AGENTS.md"
  assert_contains "$OUT" "in full"
  assert_contains "$OUT" "shorten"
  assert_not_contains "$OUT" "FIRST"
}

bytes_not_characters() {
  new_vault
  repeat 记 3000 > "$VAULT/AGENTS.md"
  hook
  assert_contains "$OUT" "shorten"
  assert_not_contains "$OUT" "记"
}

powershell_path_file() {
  new_vault
  printf '# Rules\n' > "$VAULT/AGENTS.md"
  local path=$VAULT shown=$VAULT
  if [ -n "$WINDOWS" ]; then
    path=$(cygpath -w "$VAULT")
    shown=$(cygpath -m "$VAULT")
  fi
  printf '\357\273\277%s\r\n' "$path" > "$HOME/.memory-vault/path"
  hook
  assert_contains "$OUT" "the vault is at $shown."
  assert_contains "$OUT" "# Rules"
}

odd_path() {
  local name='my "vault" é 记忆'
  [ -n "$WINDOWS" ] && name='my vault é 记忆'
  new_vault "$name"
  printf '# Rules\n' > "$VAULT/AGENTS.md"
  hook
  assert_contains "$OUT" "the vault is at $VAULT."
  assert_contains "$OUT" "# Rules"
  hook cursor
  assert_contains "$OUT" "${name//\"/\\\"}. Its rules"
}

# In UTF-8 à ends in the byte A0, which some systems take for a space.
path_ends_in_a0() {
  new_vault voilà
  printf '# Rules\n' > "$VAULT/AGENTS.md"
  printf ' %s\t\r\n' "$VAULT" > "$HOME/.memory-vault/path"
  hook
  assert_contains "$OUT" "the vault is at $VAULT."
}

cursor_json() {
  new_vault
  printf 'say "hi" \\ a\tb & c\nsecond \033 line\r\nend\n' > "$VAULT/AGENTS.md"
  hook cursor
  assert_eq "$OUT" '{"additional_context": "memory-vault: the vault is at '"$VAULT"'. Its rules follow; every path in them is relative to it.\n\nsay \"hi\" \\ a\tb & c\nsecond \u001b line\r\nend"}'
}

subagent_json() {
  local name='my "vault" é 记忆'
  [ -n "$WINDOWS" ] && name='my vault é 记忆'
  new_vault "$name"
  printf '# Rules\nRULES-BODY\n' > "$VAULT/AGENTS.md"
  hook subagent
  local shown=${VAULT//\"/\\\"}
  assert_eq "$OUT" '{"hookSpecificOutput": {"hookEventName": "SubagentStart", "additionalContext": "memory-vault: the user'"'"'s memory vault is at '"$shown"'. Before you read or write a file in it, read its rules, '"$shown"'/AGENTS.md. What they tell a session to do at its start is the main session'"'"'s to do, not yours."}}'
  assert_not_contains "$OUT" "RULES-BODY"
}

# A subagent is told nothing about a vault that is not there: the main session was.
subagent_without_vault() {
  new_home
  hook subagent
  assert_eq "$OUT" ""
  write_path "$HOME/nowhere"
  hook subagent
  assert_eq "$OUT" ""
}

writes_nothing() {
  new_vault
  printf '# Rules\n' > "$VAULT/AGENTS.md"
  local before
  before=$(find "$HOME" | sort)
  hook
  assert_contains "$OUT" "# Rules"
  assert_eq "$(find "$HOME" | sort)" "$before"
}

# MSYS sets HOME by itself, so this can only be seen elsewhere.
userprofile_without_home() {
  [ -n "$WINDOWS" ] && return
  new_vault
  printf '# Rules\n' > "$VAULT/AGENTS.md"
  export USERPROFILE=$HOME
  unset HOME
  hook
  assert_contains "$OUT" "# Rules"
}

run_tests no_path_file empty_path_file vault_missing rules_missing normal at_limit over_limit \
  bytes_not_characters powershell_path_file odd_path path_ends_in_a0 cursor_json subagent_json subagent_without_vault writes_nothing \
  userprofile_without_home

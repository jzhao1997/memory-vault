#!/usr/bin/env bash
. tests/lib.sh

PLUGINS=".claude-plugin/plugin.json .codex-plugin/plugin.json .cursor-plugin/plugin.json"

# Prints every value of the string field <name> in <file>, one a line.
json_values() {
  sed -n 's/.*"'"$1"'": *"\([^"]*\)".*/\1/p' "$2"
}

versions_match() {
  local file
  for file in $PLUGINS; do
    assert_eq "$file $(json_values version "$file")" "$file 0.2.3"
  done
}

names_match() {
  local file
  for file in $PLUGINS; do
    # The first name is the plugin's, the second its author's.
    assert_eq "$file $(json_values name "$file" | head -n 1)" "$file memory-vault"
  done
  file=.claude-plugin/marketplace.json
  assert_eq "$(json_values name "$file" | grep -c '^memory-vault$')" 2
  assert_eq "$(json_values source "$file")" "./"
}

# Runs scripts/run.cmd with the given arguments, as a tool on this system would.
run_wrapper() {
  if [ -n "$WINDOWS" ]; then
    powershell.exe -NoProfile -Command "& '$(cygpath -w "$REPO/scripts/run.cmd")' $*; exit \$LASTEXITCODE" | tr -d '\r'
    return "${PIPESTATUS[0]}"
  fi
  "$REPO/scripts/run.cmd" "$@"
}

make_vault() {
  new_home
  mkdir -p "$HOME/.memory-vault" "$HOME/my memory"
  printf '# Rules\nRead "index.md"\n' > "$HOME/my memory/AGENTS.md"
  printf '%s\n' "$HOME/my memory" > "$HOME/.memory-vault/path"
}

wrapper_runs() {
  make_vault
  local expected out
  expected=$("${BASH:-bash}" scripts/session-start)
  assert_contains "$expected" "# Rules"
  out=$(run_wrapper session-start)
  assert_eq "status $?" "status 0"
  assert_eq "$out" "$expected"
  assert_eq "$(run_wrapper session-start cursor)" "$("${BASH:-bash}" scripts/session-start cursor)"
}

wrapper_passes_on_the_status() {
  local status=0
  run_wrapper no-such-script > "$SCRATCH/out" 2>&1 || status=$?
  assert_eq "$status" 127
}

# Runs the wrapper where Git Bash is in none of its usual places, with a Store launcher named
# bash.exe and the system's own folder on the PATH, then the folders given. Both launch WSL.
run_without_git_bash() {
  local fake
  mkdir -p "$SCRATCH/local app data/Microsoft/WindowsApps"
  # The short name (LOCALA~1), which Windows itself uses in some environment variables.
  fake=$(cygpath -d "$SCRATCH/local app data")
  cp "$(cygpath -u "$SYSTEMROOT")/System32/where.exe" "$SCRATCH/local app data/Microsoft/WindowsApps/bash.exe"
  powershell.exe -NoProfile -Command "
    # Windows sets ProgramFiles from ProgramW6432 in every new process.
    \$env:ProgramFiles = '$fake'; \$env:ProgramW6432 = '$fake'
    \${env:ProgramFiles(x86)} = '$fake'; \$env:LOCALAPPDATA = '$fake'
    \$env:PATH = '$fake\\Microsoft\\WindowsApps;' + \$env:SystemRoot + '\\System32;$1'
    & '$(cygpath -w "$REPO/scripts/run.cmd")' session-start; exit \$LASTEXITCODE" 2>&1 | tr -d '\r'
  return "${PIPESTATUS[0]}"
}

wrapper_without_bash() {
  [ -n "$WINDOWS" ] || return 0
  make_vault
  local out
  out=$(run_without_git_bash "")
  assert_eq "status $?" "status 0"
  assert_eq "$out" ""
}

wrapper_skips_wsl() {
  [ -n "$WINDOWS" ] || return 0
  make_vault
  assert_eq "$(run_without_git_bash "$(cygpath -w /bin)")" "$(bash scripts/session-start)"
}

# The default install puts only Git's cmd folder on the PATH, wherever Git itself is.
wrapper_finds_bash_beside_git() {
  [ -n "$WINDOWS" ] || return 0
  make_vault
  assert_eq "$(run_without_git_bash "$(cygpath -w /cmd)")" "$(bash scripts/session-start)"
}

# The folder is quoted as the setup skill says.
wrapper_keeps_the_folder() {
  new_home
  local name folder
  for name in "my memory" "O'Brien" "R&D" "a^b" "(x86) é 记忆"; do
    folder="$HOME/$name"
    if [ -n "$WINDOWS" ]; then
      folder=$(cygpath -w "$folder")
      run_wrapper vault copy "\"\`\"$folder\`\"\"" > /dev/null
      run_wrapper vault save-path "\"\`\"$folder\\\`\"\"" > /dev/null
    else
      run_wrapper vault copy "$folder" > /dev/null
      run_wrapper vault save-path "$folder/" > /dev/null
    fi
    [ -f "$HOME/$name/AGENTS.md" ] || fail "no vault in [$name]: $(ls "$HOME")"
    [ "$(cat "$HOME/.memory-vault/path")/AGENTS.md" -ef "$HOME/$name/AGENTS.md" ] ||
      fail "[$name] was saved as [$(cat "$HOME/.memory-vault/path")]"
  done
}

wrapper_is_executable() {
  assert_contains "$(git ls-files -s scripts/run.cmd)" "100755"
}

# Claude Code's subagent hook is in a file of its own: Codex reads hooks/hooks.json too.
claude_hooks() {
  local file
  file=$(json_values hooks .claude-plugin/plugin.json)
  assert_eq "$file" "./hooks/hooks-claude.json"
  assert_contains "$(cat "$file")" '"SubagentStart"'
  assert_contains "$(cat "$file")" 'scripts/session-start\" subagent'
  assert_not_contains "$(cat hooks/hooks.json)" "SubagentStart"
}

install_docs() {
  local install part
  assert_contains "$(cat README.md)" \
    "https://raw.githubusercontent.com/jzhao1997/memory-vault/main/docs/install.md"
  install=$(cat docs/install.md)
  for part in "claude plugin marketplace add jzhao1997/memory-vault" \
    "claude plugin install memory-vault@memory-vault" \
    "codex plugin marketplace add jzhao1997/memory-vault" \
    "codex plugin add memory-vault@memory-vault" "skills/setup/SKILL.md" \
    "/memory-vault:setup" "\$memory-vault:setup" "~/.cursor/plugins/local/memory-vault" experimental; do
    assert_contains "$install" "$part"
  done
}

run_tests versions_match names_match wrapper_runs wrapper_passes_on_the_status \
  wrapper_without_bash wrapper_skips_wsl wrapper_finds_bash_beside_git \
  wrapper_keeps_the_folder wrapper_is_executable claude_hooks install_docs

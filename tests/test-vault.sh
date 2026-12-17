#!/usr/bin/env bash
. tests/lib.sh

vault() {
  "${BASH:-bash}" "$REPO/scripts/vault" "$@"
}

# Each test works in a fresh folder of its own, outside any repo.
new_place() {
  new_home
  cd "$HOME" || exit 1
}

# Prints every file below the current folder with its content's checksum.
snapshot() {
  find . -type f -exec cksum {} + | sort
}

inspect_empty() {
  new_place
  mkdir empty cloned
  git init -q cloned
  assert_eq "$(vault inspect missing)" empty
  assert_eq "$(vault inspect empty)" empty
  assert_eq "$(vault inspect cloned)" empty
}

inspect_vault() {
  new_place
  mkdir -p memory/Daily
  touch memory/AGENTS.md memory/index.md
  assert_eq "$(vault inspect memory)" vault
  git init -q memory
  assert_eq "$(vault inspect memory)" vault
}

inspect_has_rules() {
  new_place
  mkdir a b
  touch a/AGENTS.md b/CLAUDE.md b/index.md
  assert_eq "$(vault inspect a)" has-rules
  assert_eq "$(vault inspect b)" has-rules
}

inspect_other() {
  new_place
  mkdir a b
  touch a/index.md b/.hidden file
  assert_eq "$(vault inspect a)" other
  assert_eq "$(vault inspect b)" other
  assert_eq "$(vault inspect file)" other
}

inspect_inside_repo() {
  new_place
  git init -q project
  mkdir project/there
  local root
  root=$(git -C project rev-parse --show-toplevel)
  assert_eq "$(vault inspect project/there)" "empty
inside-repo $root"
  assert_eq "$(vault inspect project/not/yet)" "empty
inside-repo $root"
}

copy_empty() {
  new_place
  local out
  out=$(vault copy "new/my memory")
  assert_eq "status $?" "status 0"
  assert_contains "$out" "created AGENTS.md"
  assert_contains "$out" "created .gitignore"
  assert_not_contains "$out" "kept"
  assert_eq "$(vault inspect "new/my memory")" vault
  cd "new/my memory" || exit 1
  [ -f .gitignore ] || fail "no .gitignore"
  [ ! -e gitignore ] || fail "gitignore was copied under its template name"
  [ -d Plans/archive ] && [ -d Attachments ] || fail "a folder is missing"
  cmp AGENTS.md "$REPO/template/AGENTS.md" || fail "the rules differ"
}

copy_into_a_cloned_repo() {
  new_place
  git init -q cloned
  vault copy cloned > out || fail "refused"
  assert_eq "$(vault inspect cloned)" vault
}

copy_keeps_files() {
  new_place
  mkdir notes
  printf MINE > notes/index.md
  assert_contains "$(vault copy notes)" "kept index.md"
  assert_eq "$(cat notes/index.md)" MINE
  assert_eq "$(vault inspect notes)" vault
}

copy_refuses_rules() {
  new_place
  mkdir project
  printf MINE > project/CLAUDE.md
  local before status=0
  before=$(snapshot)
  vault copy project > /dev/null 2>&1 || status=$?
  assert_eq "$status" 1
  assert_eq "$(snapshot)" "$before"
}

copy_twice() {
  new_place
  local first
  first=$(vault copy memory)
  assert_contains "$first" "created index.md"
  assert_eq "$(vault copy memory)" "${first//created /kept }"
}

# An agent may quote the ~, and then no shell expands it.
home_folder() {
  new_place
  mkdir elsewhere
  cd elsewhere || exit 1
  vault copy '~/memory' > /dev/null
  assert_eq "$(vault inspect "$HOME/memory")" vault
  [ ! -e '~' ] || fail "a folder named ~ was made"
}

save_path() {
  new_place
  local folder saved
  for folder in memory "my memory"; do
    vault copy "$folder" > /dev/null
    vault save-path "$folder" > /dev/null || fail "refused"
    saved=$(cat .memory-vault/path)
    case "$saved" in
      /* | [A-Z]:/*) ;;
      *) fail "not absolute: $saved" ;;
    esac
    assert_not_contains "$saved" "\\"
    assert_eq "$(wc -l < .memory-vault/path | tr -d ' ')" 1
    cmp "$saved/AGENTS.md" "$folder/AGENTS.md" || fail "another folder: $saved"
    assert_contains "$("${BASH:-bash}" "$REPO/scripts/session-start")" "the vault is at $saved. Its rules follow"
  done
}

save_path_refuses() {
  new_place
  mkdir notes
  touch notes/a.md
  local folder status
  for folder in notes missing; do
    status=0
    vault save-path "$folder" > /dev/null 2>&1 || status=$?
    assert_eq "$status" 1
  done
  [ ! -e .memory-vault/path ] || fail "a path was written"
}

windows_path() {
  [ -n "$WINDOWS" ] || return 0
  new_place
  local folder
  folder="$(cygpath -w "$HOME")\\deep\\memory"
  vault copy "$folder" > /dev/null
  assert_eq "$(vault inspect "$folder")" vault
  vault save-path "$folder" > /dev/null
  assert_eq "$(cat .memory-vault/path)" "$(cygpath -m "$HOME")/deep/memory"
}

run_tests inspect_empty inspect_vault inspect_has_rules inspect_other inspect_inside_repo \
  copy_empty copy_into_a_cloned_repo copy_keeps_files copy_refuses_rules copy_twice home_folder \
  save_path save_path_refuses windows_path

#!/usr/bin/env bash
. tests/lib.sh

rules_fit() {
  local size
  size=$(wc -c < template/AGENTS.md) || fail "no rules"
  [ "$size" -lt 5000 ] || fail "the rules have $size bytes"
}

claude_imports() {
  assert_eq "$(cat template/CLAUDE.md)" "@AGENTS.md"
}

five_statuses() {
  local rules status
  rules=$(cat template/AGENTS.md)
  for status in proposed approved in-progress implemented rejected; do
    assert_contains "$rules" "\`$status\`"
  done
}

index_headings() {
  assert_eq "$(grep '^##' template/index.md)" "## Wiki: any project
## Open Plans
## Recent Sessions
### Older
## Maintenance"
}

# Prints the sort direction of the view <name> in wiki.base.
sort_direction() {
  sed -n "/name: $1/,/direction:/s/.*direction: //p" template/Wiki/wiki.base
}

oldest_first() {
  assert_eq "$(sort_direction 'Oldest update first')" ASC
  assert_eq "$(sort_direction 'Recently updated')" DESC
}

run_tests rules_fit claude_imports five_statuses index_headings oldest_first

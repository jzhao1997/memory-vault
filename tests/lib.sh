# Sourced by every test file, from the repo's root. A test is a function; run_tests runs each in a
# subshell, so its HOME and its failure are its own.

REPO=$(pwd)
SCRATCH=$(mktemp -d)
trap 'rm -rf "$SCRATCH"' EXIT

case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*) WINDOWS=1 ;;
  *) WINDOWS= ;;
esac

# Sets HOME to a fresh folder.
new_home() {
  HOME=$(mktemp -d "$SCRATCH/home.XXXXXX")
  export HOME
}

fail() {
  echo "FAIL $TEST: $1"
  # Shows the failure on the run's page, where no one needs to sign in to read it.
  [ -z "${GITHUB_ACTIONS:-}" ] || echo "::error title=$TEST::${1//$'\n'/%0A}"
  exit 1
}

assert_contains() {
  case "$1" in *"$2"*) ;; *) fail "expected to find [$2] in [$1]" ;; esac
}

assert_not_contains() {
  case "$1" in *"$2"*) fail "did not expect [$2] in [$1]" ;; esac
}

assert_eq() {
  [ "$1" = "$2" ] || fail "expected [$2], got [$1]"
}

run_tests() {
  local failed=0
  for TEST in "$@"; do
    if ("$TEST"); then echo "ok   $TEST"; else failed=1; fi
  done
  exit "$failed"
}

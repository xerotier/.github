#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# check-license.sh -- fail when the organization profile stops stating the
# licensing model in the canonical words, or loses the links that qualify it.
#
# Why this exists
# ---------------
# profile/README.md is the first page a reader sees for the organization, and
# its License section is the only licensing statement this repository makes.
# The words are not this repository's to choose: they are a verbatim copy of
# Erebine/platform's Resources/licensing/model-statement.txt, which every
# public surface repeats so that no two of them describe the same terms
# differently. A copy that drifts -- one word changed, one sentence dropped --
# says something the other surfaces do not, and nothing else in this
# repository would notice. The two links matter for the same reason: the
# statement is a summary, and it is only safe as a summary while the
# documents that qualify it are one click away.
#
# The canonical text is pinned in this script rather than fetched, so the
# check needs no token and no network and does not break when platform moves.
# When platform's statement changes, update EXPECTED here in the same change
# that updates profile/README.md.
#
# What "verbatim" means here
# --------------------------
# Both sides are normalized before the comparison: markdown blockquote
# markers at line start and backticks are removed, and whitespace runs
# collapse to one space. So the profile may re-wrap the statement or quote
# it, but no word or punctuation mark may change.
#
# Usage
# -----
#   scripts/check-license.sh              # check the repository
#   scripts/check-license.sh --self-test  # run against fixtures
#
# Exit status: 0 pass, 1 check failed, 2 usage error.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Erebine/platform Resources/licensing/model-statement.txt, verbatim.
read -r -d '' EXPECTED <<'TXT' || true
Erebine is MIT-licensed agents, an open API, a proprietary control plane.
The erectl client and the EIM and EEM agents are distributed as MIT-licensed
binaries. The Erebine platform (router, control plane, frontend) is proprietary.
Documentation and design papers are published under CC BY 4.0.
TXT

# The documents the statement summarizes. Both must be linked from the
# profile, because the statement is a summary and only they are complete.
REQUIRED_LINKS=(
  "https://erebine.ai/docs/license"
  "https://erebine.ai/trademark"
)

# Collapses a file to the words and punctuation a reader sees.
normalize() {
  sed -e 's/^[[:space:]]*>[[:space:]]\{0,1\}//' -e 's/`//g' "$1" \
    | tr '\n' ' ' | tr -s '[:space:]' ' ' | sed -e 's/^ //' -e 's/ $//'
}

# Runs every check under ROOT. Prints one line per check and returns 0 when
# all of them pass.
check_tree() {
  local root="$1" failed=0 profile="$1/profile/README.md" license="$1/LICENSE"

  if [ ! -s "$profile" ]; then
    echo "FAIL profile/README.md: missing or empty"
    return 1
  fi

  if [ -s "$license" ]; then
    echo "ok   LICENSE: present and non-empty"
  else
    echo "FAIL LICENSE: missing or empty"
    failed=1
  fi

  local wanted
  wanted="$(printf '%s\n' "$EXPECTED" | sed 's/`//g' | tr '\n' ' ' \
    | tr -s '[:space:]' ' ' | sed -e 's/^ //' -e 's/ $//')"
  if normalize "$profile" | grep -qF -- "$wanted"; then
    echo "ok   profile/README.md: canonical licensing statement present verbatim"
  else
    echo "FAIL profile/README.md: canonical licensing statement not found verbatim"
    echo "     expected, normalized: $wanted"
    failed=1
  fi

  local link
  for link in "${REQUIRED_LINKS[@]}"; do
    if grep -qF -- "$link" "$profile"; then
      echo "ok   profile/README.md: links $link"
    else
      echo "FAIL profile/README.md: does not link $link"
      failed=1
    fi
  done

  local file
  for file in "$profile" "$license"; do
    [ -f "$file" ] || continue
    if LC_ALL=C grep -qn '[^[:print:][:space:]]' "$file"; then
      echo "FAIL ${file#"$root"/}: non-ASCII bytes"
      LC_ALL=C grep -n '[^[:print:][:space:]]' "$file" | head -5
      failed=1
    else
      echo "ok   ${file#"$root"/}: ASCII only"
    fi
  done

  if [ "$failed" -ne 0 ]; then
    echo "The License section of profile/README.md must repeat Erebine/platform's"
    echo "Resources/licensing/model-statement.txt unchanged and keep both links."
  fi
  return "$failed"
}

# Builds fixture trees and proves the check passes a re-wrapped, quoted copy
# and fails a changed word, a dropped sentence, a missing link, a missing
# profile, and a non-ASCII byte.
self_test() {
  local tmp status=0 case_name
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN

  local good="$tmp/good"
  mkdir -p "$good/profile"
  printf 'MIT License\n' >"$good/LICENSE"
  {
    printf '# Erebine.ai\n\n## License\n\n'
    printf '> Erebine is MIT-licensed agents, an open API, a proprietary\n'
    printf '> control plane. The `erectl` client and the EIM and EEM agents are\n'
    printf '> distributed as MIT-licensed binaries. The Erebine platform (router,\n'
    printf '> control plane, frontend) is proprietary. Documentation and design\n'
    printf '> papers are published under CC BY 4.0.\n\n'
    printf -- '- Licensing details: https://erebine.ai/docs/license\n'
    printf -- '- Trademark policy: https://erebine.ai/trademark\n'
  } >"$good/profile/README.md"

  if check_tree "$good" >/dev/null; then
    echo "self-test ok   a re-wrapped, quoted, backticked copy passes"
  else
    echo "self-test FAIL a re-wrapped, quoted, backticked copy should pass"
    check_tree "$good" || true
    status=1
  fi

  for case_name in changed-word dropped-sentence missing-link no-profile non-ascii; do
    local bad="$tmp/$case_name"
    cp -r "$good" "$bad"
    case "$case_name" in
      changed-word)
        sed -i 's/MIT-licensed agents/Apache-licensed agents/' \
          "$bad/profile/README.md" ;;
      dropped-sentence)
        sed -i '/CC BY 4.0/d' "$bad/profile/README.md" ;;
      missing-link)
        sed -i '/erebine.ai\/trademark/d' "$bad/profile/README.md" ;;
      no-profile)
        rm -f "$bad/profile/README.md" ;;
      non-ascii)
        printf 'Copyright \302\251 2026\n' >>"$bad/profile/README.md" ;;
    esac
    if check_tree "$bad" >/dev/null 2>&1; then
      echo "self-test FAIL $case_name should fail"
      status=1
    else
      echo "self-test ok   $case_name fails"
    fi
  done
  return "$status"
}

case "${1:-}" in
  "") check_tree "$REPO_ROOT" ;;
  --self-test) self_test ;;
  *) echo "usage: $0 [--self-test]" >&2; exit 2 ;;
esac

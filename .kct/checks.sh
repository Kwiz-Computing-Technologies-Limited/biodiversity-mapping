#!/bin/sh
# KCT local checks (kct-lifecycle PR gate, D-086). This repository holds only its code review file, so that is what is checked.
# When code is added here, add its tests to this file.
set -u
f=.github/workflows/claude-review.yml; bad=0
ok() { echo "ok - $1"; }; no() { echo "not ok - $1"; bad=$((bad + 1)); }
if ruby -ryaml -e 'YAML.load_file(ARGV[0])' "$f" 2>/dev/null; then ok "the review file is valid YAML"; else no "the review file is not valid YAML"; fi
if [ "$(grep -c 'secrets\.CLAUDE_REVIEW_API_KEY' "$f")" -eq 2 ] && ! grep -q 'secrets\.ANTHROPIC_API_KEY' "$f"; then ok "both reviews read CLAUDE_REVIEW_API_KEY"; else no "a review reads its key by another name"; fi
extra=$(git ls-files | grep -v -e '^\.github/workflows/claude-review\.yml$' -e '^\.kct/' -e '^README' -e '^\.gitignore$' || true)
if [ -z "$extra" ]; then ok "no code without a check"; else no "files with no check here: $extra"; fi
echo "# summary: 3 checks, $((3 - bad)) ok, $bad failed"
[ "$bad" -eq 0 ]

#!/usr/bin/env sh
# Fails when merged coverage (coverage/Cobertura.xml from `just coverage`) is below the thresholds.
# Usage: scripts/check-coverage.sh <min-line-%> <min-branch-%>
# Raise the thresholds as the code grows; never lower them to get green (add tests instead).
set -eu
min_line="$1"
min_branch="$2"
report="coverage/Cobertura.xml"

[ -f "$report" ] || { echo "missing $report: run 'just test' first"; exit 1; }

rate() {
  grep -o "$1=\"[0-9.]*\"" "$report" | head -1 | cut -d'"' -f2
}

line=$(rate line-rate)
branch=$(rate branch-rate)

awk -v line="$line" -v branch="$branch" -v min_line="$min_line" -v min_branch="$min_branch" 'BEGIN {
  printf "line coverage %.1f%% (min %s%%), branch coverage %.1f%% (min %s%%)\n", line * 100, min_line, branch * 100, min_branch
  if (line * 100 < min_line || branch * 100 < min_branch) {
    print "Coverage below threshold: add tests for the uncovered code (coverage/index.html shows it)."
    exit 1
  }
}'

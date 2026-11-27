#!/usr/bin/env bash
# Checks the Clean Architecture dependency rules described in ARCHITECTURE.md.
#
# Usage:
#   tool/check_architecture.sh                 # check every feature
#   tool/check_architecture.sh favorites cart  # check only these features
#
# Exits with 1 when a rule is broken, so it can run in CI.
set -uo pipefail

cd "$(dirname "$0")/.."

PKG="package:cheering"
violations=0

if [ "$#" -gt 0 ]; then
  features="$*"
else
  features=$(ls lib/features)
fi

report() { # rule, matches
  local rule="$1" matches="$2"
  [ -z "$matches" ] && return
  local count
  count=$(printf '%s\n' "$matches" | wc -l | tr -d ' ')
  violations=$((violations + count))
  printf '\n✗ %s (%s)\n' "$rule" "$count"
  printf '%s\n' "$matches" | sed 's/^/    /'
}

imports() { # dir -> "file:line:import ..." lines
  [ -d "$1" ] || return 0
  /usr/bin/grep -rnE "^import '" "$1" --include='*.dart' || true
}

for f in $features; do
  dir="lib/features/$f"
  [ -d "$dir" ] || { echo "Unknown feature: $f"; exit 2; }

  # 1. Domain is plain Dart: no Flutter, no infrastructure, no outer layers.
  report "[$f] domain must not depend on Flutter, infrastructure, data or presentation" \
    "$(imports "$dir/domain" | /usr/bin/grep -E "package:flutter/|package:(dio|hive|hive_flutter|get_it)/|/data/|/presentation/|$PKG/core/(network|cache|storage|services|di|router)/")"

  # 1b. Another feature's types reach a domain only through its domain
  #     barrel, and a data layer only through its domain or data barrel.
  #     The full barrel also exports widgets, routes and DI, which would
  #     pull Flutter and presentation into these layers.
  report "[$f] domain may use other features only through <name>_domain.dart" \
    "$(imports "$dir/domain" | /usr/bin/grep -E "$PKG/features/" | /usr/bin/grep -vE "$PKG/features/$f/" | /usr/bin/grep -vE "$PKG/features/([a-z_]+)/\1_domain\.dart'")"
  report "[$f] data may use other features only through <name>_domain.dart or <name>_data.dart" \
    "$(imports "$dir/data" | /usr/bin/grep -E "$PKG/features/" | /usr/bin/grep -vE "$PKG/features/$f/" | /usr/bin/grep -vE "$PKG/features/([a-z_]+)/\1_(domain|data)\.dart'")"

  # 1c. Layer barrels export only their layer.
  if [ -f "$dir/${f}_domain.dart" ]; then
    report "[$f] ${f}_domain.dart may export only domain/ files" \
      "$(/usr/bin/grep -nE "^export '" "$dir/${f}_domain.dart" | /usr/bin/grep -vE "^[0-9]+:export 'domain/")"
  fi
  if [ -f "$dir/${f}_data.dart" ]; then
    report "[$f] ${f}_data.dart may export only domain/, data/ and ${f}_domain.dart" \
      "$(/usr/bin/grep -nE "^export '" "$dir/${f}_data.dart" | /usr/bin/grep -vE "^[0-9]+:export '(domain/|data/|${f}_domain\.dart')")"
  fi

  # 2. Presentation talks to the domain only.
  report "[$f] presentation must not import a data layer" \
    "$(imports "$dir/presentation" | /usr/bin/grep -E "/data/")"

  # 3. Dependencies are injected, never looked up from widgets or blocs.
  report "[$f] presentation must not use the service locator" \
    "$(/usr/bin/grep -rnE "getIt|GetIt\.I" "$dir/presentation" --include='*.dart' 2>/dev/null || true)"

  # 4. Other features are used only through their public barrel file.
  report "[$f] other features must be imported through a barrel (<name>.dart, <name>_domain.dart, <name>_data.dart)" \
    "$(imports "$dir" | /usr/bin/grep -E "$PKG/features/" | /usr/bin/grep -vE "$PKG/features/$f/" | /usr/bin/grep -vE "$PKG/features/([a-z_]+)/\1(_domain|_data)?\.dart'")"
done

# 5. Core is feature-agnostic, and nothing below lib/app depends on it.
if [ "$#" -eq 0 ]; then
  report "shared must not depend on features" \
    "$(imports lib/shared | /usr/bin/grep -E "$PKG/features/")"
  report "core must not depend on features" \
    "$(imports lib/core | /usr/bin/grep -E "$PKG/features/")"
  report "core and features must not depend on lib/app (the composition root)" \
    "$( { imports lib/core; imports lib/features; imports lib/shared; } | /usr/bin/grep -E "$PKG/app/")"
fi

if [ "$violations" -eq 0 ]; then
  echo "✓ Architecture rules hold."
  exit 0
fi
printf '\n%s violation(s).\n' "$violations"
exit 1

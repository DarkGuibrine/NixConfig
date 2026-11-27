#!/usr/bin/env bash
set -euo pipefail

OLD_LOCK="${1:?Usage: pins-lock-diff.sh <old-pins.lock.json> <new-pins.lock.json> [markdown|subject]}"
NEW_LOCK="${2:?Usage: pins-lock-diff.sh <old-pins.lock.json> <new-pins.lock.json> [markdown|subject]}"
MODE="${3:-markdown}"

jq -rn --arg mode "$MODE" --slurpfile old_arr "$OLD_LOCK" --slurpfile new_arr "$NEW_LOCK" '
  def pins: with_entries(select(.key | startswith("$") | not));
  ($old_arr[0] // {} | pins) as $old |
  ($new_arr[0] // {} | pins) as $new |

  def short($entry):
    if $entry == null then "novo"
    else (($entry.rev // $entry.narHash // "unknown")[0:7]) end;

  def date($entry):
    if $entry == null or $entry.lastModified == null then "-"
    else ($entry.lastModified | todate[0:10]) end;

  [ $new | keys[] as $k
    | select(($old[$k] // null) != $new[$k])
    | { name: $k, old: $old[$k], new: $new[$k] }
  ] as $changes |

  if $mode == "subject" then
    ([$changes[].name] | join(", "))
  elif $mode == "markdown" then
    if ($changes | length) == 0 then
      "- Nenhuma alteração detectada."
    else
      ($changes
        | map("- `\(.name)`: \(short(.old)) → \(short(.new)) (\(date(.new)))")
        | join("\n"))
    end
  else
    empty
  end
'

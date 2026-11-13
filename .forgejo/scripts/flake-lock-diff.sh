#!/usr/bin/env bash
set -euo pipefail

OLD_LOCK="${1:?Usage: flake-lock-diff.sh <old-flake.lock> <new-flake.lock> [markdown|names|subject]}"
NEW_LOCK="${2:?Usage: flake-lock-diff.sh <old-flake.lock> <new-flake.lock> [markdown|names|subject]}"
MODE="${3:-markdown}"

jq -rn --arg mode "$MODE" --slurpfile old_arr "$OLD_LOCK" --slurpfile new_arr "$NEW_LOCK" '
  ($old_arr[0] // {}) as $old |
  ($new_arr[0] // {}) as $new |

  def resolve_step($nodes; $node_id; $key):
    ($nodes[$node_id].inputs[$key] // null) as $t |
    if $t == null then null
    elif ($t | type) == "string" then $t
    elif ($t | type) == "array" then
      reduce $t[] as $s ("root";
        if . == null then null else resolve_step($nodes; .; $s) end
      )
    else null
    end;

  def resolve_ref($nodes; $ref):
    if ($ref | type) == "string" then $ref
    elif ($ref | type) == "array" then
      reduce $ref[] as $s ("root";
        if . == null then null else resolve_step($nodes; .; $s) end
      )
    else null
    end;

  def fmt($l):
    if $l == null then "none"
    else
      (($l.rev // $l.narHash // "unknown")[:7]) as $id |
      if $l.lastModified then "\($id) (\($l.lastModified | todate[:10]))" else $id end
    end;

  def describe_root($doc):
    ($doc.nodes // {}) as $nodes |
    (($nodes.root.inputs // {}) | with_entries(
      .value as $ref |
      (resolve_ref($nodes; $ref)) as $nid |
      .value = {
        id: $nid,
        follows: (if ($ref | type) == "array" then ($ref | join(".")) else null end),
        locked: (if $nid then ($nodes[$nid].locked // null) else null end)
      }
    ));

  (describe_root($old)) as $ro |
  (describe_root($new)) as $rn |
  ([ $ro[]?.id, $rn[]?.id | select(. != null) ] | unique) as $root_ids |

  [
    (($ro | keys) + ($rn | keys) | unique[] as $k |
      ($ro[$k] // null) as $a |
      ($rn[$k] // null) as $b |
      if $a == null then
        {
          kind: "root",
          name: $k,
          line: "- `\($k)`: adicionado -> `\(fmt($b.locked))`" + (if $b.follows then " *(follows: `\($b.follows)`)*" else "" end)
        }
      elif $b == null then
        {
          kind: "root",
          name: $k,
          line: "- `\($k)`: removido (era `\(fmt($a.locked))`)"
        }
      elif $a.locked != $b.locked or $a.follows != $b.follows then
        {
          kind: "root",
          name: $k,
          line: "- `\($k)`: `\(fmt($a.locked))` -> `\(fmt($b.locked))`" + (if $b.follows then " *(follows: `\($b.follows)`)*" else "" end)
        }
      else empty end),

    (((($old.nodes // {} | keys) + ($new.nodes // {} | keys) | unique) - ["root"] - $root_ids)[] as $nid |
      ($old.nodes[$nid].locked // null) as $la |
      ($new.nodes[$nid].locked // null) as $lb |
      if $la == null and $lb != null then
        {
          kind: "indirect",
          name: "\($nid) (indireto)",
          line: "- `\($nid)` *(indireto)*: adicionado -> `\(fmt($lb))`"
        }
      elif $lb == null and $la != null then
        {
          kind: "indirect",
          name: "\($nid) (indireto)",
          line: "- `\($nid)` *(indireto)*: removido (era `\(fmt($la))`)"
        }
      elif $la != $lb then
        {
          kind: "indirect",
          name: "\($nid) (indireto)",
          line: "- `\($nid)` *(indireto)*: `\(fmt($la))` -> `\(fmt($lb))`"
        }
      else empty end)
  ] as $changes |

  if ($changes | length) == 0 then
    empty
  elif $mode == "names" then
    ($changes | map(.name) | join(", "))
  elif $mode == "subject" then
    if ($changes | length) <= 4 then
      ($changes | map(.name) | join(", "))
    else
      "\($changes | length) inputs (\($changes[:3] | map(.name) | join(", ")), ...)"
    end
  else
    ($changes | map(.line) | .[])
  end
'

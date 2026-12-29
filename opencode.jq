# Converts the merged Claude Code rules into an opencode config.
# Input: array of {"permissions": {"allow"|"ask"|"deny": [...]}} (use jq -s).
#
# opencode applies the LAST matching rule, so rules are written in the order
# allow, ask, deny to keep Claude Code's precedence (deny > ask > allow).

def rules($effect):
  map(.permissions[$effect] // []) | add // [] | unique | .[]
  | (capture("^(?<tool>Bash|Read|Edit)\\((?<pattern>.*)\\)$")
     // error("opencode.jq: unsupported rule: \(.)"))
  | {
      tool: (.tool | ascii_downcase),
      effect: $effect,
      pattern: (
        if .tool == "Bash" then
          # Bash(ls:*) -> "ls*"; anything else is already an opencode pattern
          if .pattern | endswith(":*") then .pattern[:-2] + "*" else .pattern end
        else
          # Claude: /x = project root, //x = filesystem root. opencode: x, /x
          .pattern | ltrimstr("/")
        end
      )
    };

[rules("allow"), rules("ask"), rules("deny")]
| reduce .[] as $r (
    {bash: {"*": "ask"}};
    .[$r.tool] = ((.[$r.tool] // {}) | del(.[$r.pattern]) + {($r.pattern): $r.effect})
  )
| {permission: .}

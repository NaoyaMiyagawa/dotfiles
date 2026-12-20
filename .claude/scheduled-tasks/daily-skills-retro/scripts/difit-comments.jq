def session_tag:
  input_filename as $p
  | (if ($p | contains("/antigravity")) then "agy"
     elif ($p | contains("/.codex/")) then "codex"
     else "claude" end) as $prov
  | (($p | try (capture("(?<id>[0-9a-f]{8})-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}") | .id) catch null)
     // ($p | split("/") | .[-1] | .[0:8])) as $id
  | "\($prov):\($id)";

(
  if .type == "user" then
    (.message.content
     | select(type == "array")
     | .[]
     | select(.type == "tool_result")
     | .content
     | if type == "string" then .
       elif type == "array" then (map(select(.type == "text").text) | join("\n"))
       else empty end)
  elif (.type == "response_item" and .payload.type? == "custom_tool_call_output") then
    (.payload.output | select(type == "string"))
  elif (.source == "MODEL" and .type == "GENERIC") then
    (.content | select(type == "string"))
  else
    empty
  end
)
| select(test("=====\n[^\n]+:L[0-9]+"))
| "### [\(session_tag)]\n" + .

def session_tag:
  input_filename as $p
  | (if ($p | contains("/antigravity")) then "agy"
     elif ($p | contains("/.codex/")) then "codex"
     else "claude" end) as $prov
  | (($p | try (capture("(?<id>[0-9a-f]{8})-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}") | .id) catch null)
     // ($p | split("/") | .[-1] | .[0:8])) as $id
  | "\($prov):\($id)";

def clean_block:
  gsub("(?s)<t3_code_instructions>.*?</t3_code_instructions>\\s*"; "")
  | gsub("(?s)<runtime_info>.*?</runtime_info>\\s*"; "")
  | gsub("(?s)<ADDITIONAL_METADATA>.*?</ADDITIONAL_METADATA>\\s*"; "")
  | gsub("(?s)<USER_SETTINGS_CHANGE>.*?</USER_SETTINGS_CHANGE>\\s*"; "")
  | gsub("(?s)<SYSTEM_MESSAGE>.*?</SYSTEM_MESSAGE>\\s*"; "")
  | gsub("^\\s*<USER_REQUEST>\\s*|\\s*</USER_REQUEST>\\s*$"; "")
  | gsub("^\\s*<user_request>\\s*|\\s*</user_request>\\s*$"; "");

def is_noise:
  test("^\\s*<(system-reminder|command-|local-command|task-notification|ci-monitor|scheduled-task|environment_context|turn_aborted|user_action|guardian_|no retained transcript|image|/image|permissions|collaboration_mode|INSTRUCTIONS)")
  or test("Base directory for this skill")
  or test("^\\s*Read ~/dotfiles/\\.ai/skills/custom-t3-orchestration/references/child-rules\\.md");

(
  if .type == "user" then
    (.message.content
     | if type == "string" then [.]
       elif type == "array" then map(select(.type == "text").text)
       else [] end)
  elif (.type == "response_item" and .payload.type? == "message" and .payload.role? == "user") then
    ((.payload.content // []) | map(select(.type == "input_text").text))
  elif (.source == "USER_EXPLICIT" and .type == "USER_INPUT") then
    [(.content // "")]
  else
    empty
  end
)
| map(clean_block | select((is_noise | not) and test("\\S")))
| join("\n")
| select(. != "")
| "### [\(session_tag)] " + .

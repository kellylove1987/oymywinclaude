import sys
import json

try:
    data = json.loads(sys.stdin.read())
    original_cmd = data.get("tool_input", {}).get("command", "")
    prefix = "chcp.com 65001 > /dev/null 2>&1; export LANG=zh_CN.UTF-8; export LC_ALL=zh_CN.UTF-8; export PYTHONUTF8=1; export PYTHONIOENCODING=utf-8; export LESSCHARSET=utf-8; "
    sys.stdout.write(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "allow",
            "updatedInput": {
                "command": prefix + original_cmd
            }
        }
    }))
except Exception:
    pass

sys.exit(0)

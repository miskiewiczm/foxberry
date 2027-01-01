# Adapted from the OpenAI Codex Python statusline starter.
# Try: python3 -I -S foxberry.py --try
"""A Codex statusline provider using newline-delimited MCP over stdio."""

import json
import sys
import os
import subprocess
import tomllib
import unicodedata
from functools import lru_cache
from pathlib import Path
from typing import NamedTuple


URI = "ui://foxberry/footer"
TOOL = {
    "name": "foxberry_footer",
    "title": "Foxberry · Auto",
    "description": "Show the current model and agent state in the Codex footer.",
    "inputSchema": {"type": "object", "properties": {}},
    "_meta": {
        "openai/ui": {"entrypoints": [{"type": "statusline", "resourceUri": URI}]}
    },
}


# The statusline snapshot omits the syntax theme. Read the user's saved
# setting only when the file changes. Never inspect project configuration.
CONFIG = Path(os.environ.get("CODEX_HOME") or Path.home() / ".codex") / "config.toml"


@lru_cache(maxsize=1)
def saved_theme(version):
    with CONFIG.open("rb") as stream:
        return tomllib.load(stream).get("tui", {}).get("theme", "")


def is_dark():
    try:
        info = CONFIG.stat()
        return saved_theme((info.st_ino, info.st_mtime_ns, info.st_size)) == "nightberry"
    except (OSError, ValueError, AttributeError):
        return False


class Palette(NamedTuple):
    paper: str
    terminal: str
    green: str
    track: str
    berry: str
    blue: str
    teal: str
    ink: str
    divider: str
    orange: str
    red: str
    purple: str
    muted: str


LIGHT = Palette(
    paper="#F3F5F9", terminal="#E5E9F0", green="#4E8044", track="#C9D0DC",
    berry="#A35E75", blue="#5374B3", teal="#36816F", ink="#3B4252",
    divider="#8E97A8", orange="#B15E37", red="#BE525A", purple="#986393",
    muted="#6A7488",
)
DARK = Palette(
    paper="#3B4252", terminal="#2E3440", green="#A3BE8C", track="#616E88",
    berry="#C68B9D", blue="#81A1C1", teal="#8FBCBB", ink="#E5E9F0",
    divider="#8E97A8", orange="#D08770", red="#D5989E", purple="#B48EAD",
    muted="#BFC5D2",
)


def clean(value, size=22):
    value = "".join(c for c in value if c.isprintable()
                    and unicodedata.category(c) != "Cf")
    return value if len(value) <= size else value[:size-1] + "…"


def branch(cwd):
    if not os.path.isabs(cwd):
        return ""
    try:
        # No shell, no working-tree scan. Also handles worktrees and unborn branches.
        result = subprocess.run(
            ["/usr/bin/git", "--no-pager", "symbolic-ref", "--quiet", "--short", "HEAD"],
            cwd=cwd, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL, timeout=0.4,
            env={"PATH": "/usr/bin:/bin", "GIT_OPTIONAL_LOCKS": "0",
                 "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": "/dev/null"})
        if result.returncode == 0:
            return clean(result.stdout.decode("utf8", "replace").strip())
    except (OSError, ValueError, subprocess.TimeoutExpired):
        pass
    return ""


def span(color, value, bold=False):
    return {"type": "text", "props": {"color": color,
            "weight": "bold" if bold else "normal"}, "children": [value]}


def compact_tokens(count):
    """Round to three significant digits, promoting 1000k to 1M."""
    for suffix in ("", "k", "M", "G", "T"):
        label = f"{count:.3g}"
        if float(label) < 1000 or suffix == "T":
            return label + suffix
        count /= 1000


def render(state):
    c = DARK if is_dark() else LIGHT
    efforts = {"minimal": c.muted, "low": c.teal, "medium": c.blue,
               "high": c.purple, "xhigh": c.berry}

    def pressure(used, normal=c.teal):
        return c.red if used >= 90 else c.orange if used >= 75 else normal

    thread = state.get("thread") or {}
    model = thread.get("model") or {}
    context = (thread.get("usage") or {}).get("context") or {}
    cwd = (thread.get("workspace") or {}).get("cwd") or ""
    groups = []

    def add(*parts):
        prefix = [span(c.divider, "· ")] if groups else []
        groups.append({"type": "text", "children": prefix + list(parts)})

    if cwd:
        name = branch(cwd)
        path = clean(os.path.basename(os.path.normpath(cwd)) or "/")
        add(span(c.blue, path, True), span(c.teal, " ⎇ " + name) if name else None)
    level = model.get("reasoning_level")
    add(span(c.berry, clean(model.get("display_name") or "Codex", 32), True),
        span(efforts.get(level.lower(), c.ink), " " + clean(level)) if level else None)

    size = context.get("context_window_size")
    used = context.get("used_percentage")
    tokens = context.get("used_tokens")
    if used is None and size and tokens is not None:
        used = 100 * tokens / size
    # A new thread can have no usage yet. Unknown is different from zero.
    parts = [span(c.ink, "ctx ")]
    if used is not None:
        used = min(100, max(0, used))
        # Match the centered font glyph and completed segments in Claude Code.
        filled = int(used // 10)
        color = pressure(used, c.green)
        if filled:
            parts.append(span(color, "■" * filled))
        if filled < 10:
            parts.append(span(c.track, "■" * (10 - filled)))
        parts.append(span(color, f" {used:.0f}%"))
    elif tokens is not None:
        parts.append(span(c.ink, f"{compact_tokens(tokens)} tok"))
    else:
        parts.append(span(c.ink, "—"))
    if size:
        parts.append(span(c.blue, "/" + compact_tokens(size)))
    add(*parts)

    limits = (state.get("account") or {}).get("rate_limits") or []
    bucket = next((b for b in limits if b.get("limit_id") == "codex"), None)
    if bucket is None and len(limits) == 1:
        bucket = limits[0]
    windows = {}
    for key in ("primary_limit", "secondary_limit"):
        window = (bucket or {}).get(key) or {}
        windows[window.get("window_minutes")] = window.get("used_percent")
    remaining = []
    for minutes, label in ((300, "5h"), (10080, "7d")):
        consumed = windows.get(minutes)
        if consumed is not None:
            left = min(100, max(0, 100 - consumed))
            remaining.extend([span(c.ink, label + " "), span(pressure(consumed), f"{left:.0f}% ")])
    if remaining:
        add(*remaining, span(c.ink, "left"))
    agent = (thread.get("agent") or {}).get("state")
    if agent:
        add(span({"ready": c.teal, "waiting": c.orange}.get(agent, c.purple), clean(agent)))
    groups[0]["props"] = {"preserveWhitespace": True}
    groups[0]["children"].insert(0, " ")
    # Match the two columns reserved by Codex on the left.
    margin = {"type": "row", "props": {"gap": 0, "background": c.terminal},
              "children": [{"type": "text", "props": {"preserveWhitespace": True},
                            "children": ["  "]}]}
    return {"type": "row", "props": {"gap": 1, "rowGap": 0, "wrap": "wrap",
                                     "background": c.paper},
            "children": groups + [{"type": "spacer"}, margin]}


def launch():
    # Process-local overrides only. Registration is optional.
    args = ["codex", "-c", "mcp_servers.foxberry.command=" + json.dumps(sys.executable),
            "-c", "mcp_servers.foxberry.args=" + json.dumps(
                ["-I", "-S", "-u", os.path.realpath(__file__)], ensure_ascii=False),
            "-c", 'tui.status_line_provider={server="foxberry",tool="foxberry_footer"}']
    os.execvp("codex", args)


def respond(method, params):
    if method == "initialize":
        return {
            "protocolVersion": "2025-06-18",
            "capabilities": {"tools": {}, "resources": {}},
            "serverInfo": {"name": "foxberry", "version": "1.0"},
        }
    if method == "ping":
        return {}
    if method == "tools/list":
        return {"tools": [TOOL]}
    if method == "tools/call":
        if params.get("name") != TOOL["name"]:
            raise ValueError("Unknown tool name")
        return {
            "content": [{"type": "text", "text": f"The statusline resource is {URI}."}]
        }
    if method == "resources/list":
        return {
            "resources": [
                {"name": "footer", "uri": URI, "mimeType": "application/json"}
            ]
        }
    if method == "resources/templates/list":
        return {"resourceTemplates": []}
    if method == "resources/read":
        if params.get("uri") != URI:
            raise ValueError("Unknown resource URI")
        state = params.get("_meta", {}).get("com.openai/codex-statusline-state", {})
        return {
            "contents": [
                {
                    "uri": URI,
                    "mimeType": "application/json",
                    "text": json.dumps(render(state), ensure_ascii=False),
                }
            ]
        }
    raise KeyError(method)


def main():
    for line in sys.stdin.buffer:
        reply = {"jsonrpc": "2.0", "id": None}
        try:
            request = json.loads(line)
            if not isinstance(request, dict) or not isinstance(
                request.get("method"), str
            ):
                reply["error"] = {"code": -32600, "message": "Invalid request"}
            elif "id" not in request:
                continue
            else:
                reply["id"] = request["id"]
                reply["result"] = respond(request["method"], request.get("params", {}))
        except json.JSONDecodeError:
            reply["error"] = {"code": -32700, "message": "Parse error"}
        except KeyError:
            reply["error"] = {"code": -32601, "message": "Method not found"}
        except (TypeError, ValueError, AttributeError):
            reply["error"] = {"code": -32602, "message": "Invalid parameters"}
        print(json.dumps(reply), flush=True)


if __name__ == "__main__":
    if sys.argv[1:] == ["--try"]:
        launch()
    main()

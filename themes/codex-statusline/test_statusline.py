"""Exercise the installed protocol without starting Codex or reading user data."""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


def flatten(node):
    if isinstance(node, str):
        return node
    return "".join(flatten(child) for child in node.get("children", [])) if node else ""


class FooterTest(unittest.TestCase):
    def setUp(self):
        home = tempfile.TemporaryDirectory()
        self.addCleanup(home.cleanup)
        self.config = Path(home.name) / "config.toml"
        self.proc = subprocess.Popen(
            [sys.executable, "-I", "-S", "-u", Path(__file__).with_name("foxberry.py")],
            env=dict(os.environ, CODEX_HOME=home.name),
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, encoding="utf-8",
        )
        self.addCleanup(self.close)
        self.rpc("initialize")
        tool, = self.rpc("tools/list")["tools"]
        self.assertEqual(tool["name"], "foxberry_footer")
        entry, = tool["_meta"]["openai/ui"]["entrypoints"]
        self.assertEqual(entry["type"], "statusline")
        self.uri = entry["resourceUri"]

    def close(self):
        self.proc.stdin.close()
        self.proc.stdout.close()
        self.assertEqual(self.proc.wait(timeout=5), 0)

    def rpc(self, method, **params):
        request = dict(jsonrpc="2.0", method=method, params=params, id=1)
        print(json.dumps(request), file=self.proc.stdin, flush=True)
        return json.loads(self.proc.stdout.readline())["result"]

    def read(self, **snapshot):
        result = self.rpc("resources/read", uri=self.uri,
                          _meta={"com.openai/codex-statusline-state": snapshot})
        resource, = result["contents"]
        self.assertEqual(resource["uri"], self.uri)
        return json.loads(resource["text"])

    def test_theme_change_in_same_process(self):
        for theme, paper, margin in [
            ("nightberry", "#3B4252", "#2E3440"),
            ("foxberry", "#F3F5F9", "#E5E9F0"),
        ]:
            self.config.write_text(f'[tui]\ntheme = "{theme}"\n')
            row = self.read()
            self.assertEqual(row["props"]["background"], paper)
            self.assertEqual(row["children"][-1]["props"]["background"], margin)

    def test_usage_and_thread_change(self):
        context = dict(used_tokens=180880, context_window_size=258400)
        limits = dict(limit_id="codex", primary_limit=dict(window_minutes=300, used_percent=18),
                      secondary_limit=dict(window_minutes=10080, used_percent=111))
        row = self.read(thread=dict(id="a", usage=dict(context=context)),
                        account=dict(rate_limits=[limits]))
        self.assertIn("■" * 10 + " 70%/258k", flatten(row))
        self.assertIn("5h 82% 7d 0% left", flatten(row))
        empty = flatten(self.read(thread=dict(id="b")))
        self.assertIn("ctx —", empty)
        self.assertNotIn("left", empty)
        self.assertNotIn("258k", empty)

    def test_context_colors(self):
        for used, color in [(70, "#4E8044"), (75, "#B15E37"), (90, "#BE525A")]:
            row = self.read(thread=dict(usage=dict(context=dict(used_percentage=used))))
            spans = [part for group in row["children"] if group["type"] == "text"
                     for part in group["children"] if isinstance(part, dict)]
            bar = [part for part in spans if "■" in flatten(part)]
            self.assertEqual(len(flatten(bar[0])), used // 10)
            self.assertEqual(bar[0]["props"]["color"], color)


if __name__ == "__main__":
    unittest.main()

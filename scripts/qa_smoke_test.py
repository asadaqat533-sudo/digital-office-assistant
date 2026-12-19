#!/usr/bin/env python3
"""Dependency-free smoke checks for the Digital Office single-page app."""
from collections import Counter
from html.parser import HTMLParser
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HTML = Path("index.html")
if not HTML.is_file():
    raise SystemExit("FAIL: index.html is missing")

source = HTML.read_text(encoding="utf-8")

class AuditParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = []
        self.inline_scripts = []
        self.in_inline_script = False
        self.current_script = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if "id" in attrs:
            self.ids.append(attrs["id"])
        if tag == "script" and not attrs.get("src"):
            self.in_inline_script = True
            self.current_script = []

    def handle_data(self, data):
        if self.in_inline_script:
            self.current_script.append(data)

    def handle_endtag(self, tag):
        if tag == "script" and self.in_inline_script:
            self.inline_scripts.append("".join(self.current_script))
            self.in_inline_script = False

parser = AuditParser()
parser.feed(source)
parser.close()

duplicates = sorted(k for k, n in Counter(parser.ids).items() if n > 1)
if duplicates:
    raise SystemExit("FAIL: duplicate HTML IDs: " + ", ".join(duplicates))

required_ids = [
    "taskList", "projectList", "addForm", "cloudLoginForm",
    "officeBackupFile", "aiBuildPrompt", "executiveReportNote",
]
missing = [item for item in required_ids if item not in parser.ids]
if missing:
    raise SystemExit("FAIL: required dashboard elements missing: " + ", ".join(missing))

required_features = [
    "digitalOfficeTasksV1", "digitalOfficeProjectsV1",
    "function renderProjects()", "function officeSyncWorkspace()",
    "function officeReadWorkspace()", "function renderExecutiveReports()",
]
missing_features = [item for item in required_features if item not in source]
if missing_features:
    raise SystemExit("FAIL: expected app feature markers missing: " + ", ".join(missing_features))

if not parser.inline_scripts:
    raise SystemExit("FAIL: no inline application JavaScript found")

node = subprocess.run(["node", "--version"], capture_output=True, text=True)
if node.returncode != 0:
    raise SystemExit("FAIL: Node.js is required for JavaScript syntax validation")

for number, script in enumerate(parser.inline_scripts, start=1):
    with tempfile.NamedTemporaryFile("w", suffix=".js", encoding="utf-8", delete=False) as handle:
        handle.write(script)
        temp_path = handle.name
    result = subprocess.run(["node", "--check", temp_path], capture_output=True, text=True)
    Path(temp_path).unlink(missing_ok=True)
    if result.returncode != 0:
        print(result.stdout, end="")
        print(result.stderr, end="", file=sys.stderr)
        raise SystemExit(f"FAIL: inline JavaScript block {number} has a syntax error")

print(f"PASS: HTML parsed; {len(parser.ids)} IDs unique; required dashboard elements/features present.")
print(f"PASS: {len(parser.inline_scripts)} inline JavaScript block(s) passed Node syntax validation.")

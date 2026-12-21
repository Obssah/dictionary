"""Check every link and picture inside the Markdown files. Run from the repository root: python3 tools/check_docs.py"""
import re
import subprocess
import sys
from pathlib import Path


def slug(heading):
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", heading).replace("`", "").strip().lower()
    return re.sub(r"[^\w\- ]", "", text).replace(" ", "-")


files = [Path(f) for f in subprocess.run(["git", "ls-files", "-co", "--exclude-standard", "*.md"], capture_output=True, text=True, check=True).stdout.split("\n") if f]
texts = {f.resolve(): re.sub(r"```.*?```", "", f.read_text(encoding="utf-8"), flags=re.S) for f in files}
headings = {f: {slug(h) for h in re.findall(r"^#+ (.+)$", t, re.M)} for f, t in texts.items()}
broken = total = 0
for file, text in texts.items():
    for link in re.findall(r"\]\(([^)\s]+)\)", text) + re.findall(r'src="([^"]+)"', text):
        if re.match(r"[a-z]+:", link): continue
        total += 1
        path, _, anchor = link.partition("#")
        target = (file.parent / path).resolve() if path else file
        if not target.exists() or (anchor and anchor not in headings.get(target, ())):
            broken += 1
            print(f"{file.relative_to(Path.cwd())}: {link}")
print(f"{total} links, {broken} broken")
sys.exit(bool(broken))

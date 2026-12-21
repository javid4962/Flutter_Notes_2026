"""Run from the checkout root with Python 3.10+. Checks local Markdown paths and the pilot lesson."""
from pathlib import Path
from urllib.parse import unquote
import re
import subprocess

files = set(subprocess.check_output(
    ["git", "ls-files", "--cached", "--others", "--exclude-standard"], text=True
).splitlines())
errors = []
links = 0
for name in sorted(files):
    if not name.endswith(".md"):
        continue
    path = Path(name)
    fence = False
    for line_no, line in enumerate(path.read_text(encoding="utf8").splitlines(), 1):
        if line.lstrip().startswith("```"):
            fence = not fence
        if fence:
            continue
        for url in re.findall(r"\]\(([^)\s]+)\)", line):
            if url.startswith(("#", "http:", "https:", "mailto:")):
                continue
            target = unquote(url.split("#")[0])
            dest = (path.parent / target).resolve()
            if not dest.is_relative_to(Path.cwd()):
                errors.append(f"{path}:{line_no} outside checkout {target}")
                continue
            rel = dest.relative_to(Path.cwd()).as_posix()
            if rel not in files and not any(f.startswith(rel + "/") for f in files):
                errors.append(f"{name}:{line_no} missing {target}")
            links += 1

lesson = Path("dart_programming/01-Dart_Fundamentals/lessons/09-arithmetic-division-and-modulo.md").read_text(encoding="utf8")
if re.findall(r"^#+ (\d+)\.", lesson, re.M) != list(map(str, range(1, 30))):
    errors.append("Expected lesson sections 1 through 29")
if len(re.findall(r"^\| \d+ \|", lesson.split("## 23.")[1].split("## 24.")[0], re.M)) != 10:
    errors.append("Expected ten practice tasks")
if len(re.findall(r"^\d+\. \*\*", lesson.split("## 25.")[1].split("## 26.")[0], re.M)) != 18:
    errors.append("Expected eighteen interview questions")
for source in ["bin/division.dart", "lib/arithmetic.dart"]:
    if (Path("dart_programming/dart_playground") / source).read_text(encoding="utf8").strip() not in lesson:
        errors.append(f"Pilot lesson differs from {source}")
print(f"Checked {links} local link paths and the division workshop. {len(errors)} issues.")
for error in errors:
    print(error)
raise SystemExit(int(bool(errors)))

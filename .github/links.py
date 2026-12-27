"""Checks that every link from one page of this repository to another goes somewhere, and to a heading that's there.

    python3 .github/links.py
"""

import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
FENCE = re.compile(r"^```.*?^```", re.S | re.M)
LINK = re.compile(r"\]\(([^)#\s]*)(?:#([^)\s]*))?\)")


def anchors(text):
    """The names that GitHub gives a page's headings. It numbers those that come again."""
    seen, names = {}, set()
    for title in re.findall(r"^#{1,6}\s+(.*)$", FENCE.sub("", text), re.M):
        title = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", title).strip().lower()
        name = re.sub(r"\s", "-", re.sub(r"[^\w\s-]", "", title))
        count = seen.get(name, 0)
        seen[name] = count + 1
        names.add(f"{name}-{count}" if count else name)
    return names


def main():
    listed = subprocess.run(["git", "ls-files", "-z"], cwd=ROOT, capture_output=True, text=True, check=True)
    files = [ROOT / name for name in listed.stdout.split("\0") if name]
    known = {ROOT, *files, *(folder for file in files for folder in file.parents)}
    pages = {file: file.read_text(encoding="utf-8") for file in files if file.suffix == ".md" and file.exists()}
    headings = {file: anchors(text) for file, text in pages.items()}
    count, wrong = 0, []
    for page, text in pages.items():
        for path, heading in LINK.findall(FENCE.sub("", text)):
            if re.match(r"[a-z]+:", path):
                continue
            count += 1
            to = pathlib.Path(*(page.parent / path).parts).resolve() if path else page
            if to not in known or heading and to in headings and heading not in headings[to]:
                wrong.append(f"{page.relative_to(ROOT)}: {path}{'#' + heading if heading else ''}")
    if wrong:
        sys.exit("links.py: these go nowhere:\n" + "\n".join(wrong))
    print(f"{count} links are right")


main()

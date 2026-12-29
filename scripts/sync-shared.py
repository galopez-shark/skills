#!/usr/bin/env python3
"""Copy shared/ sources into the skills. `--check` only reports the copies that differ."""
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SHARED = ROOT / "shared"
GUARD = "pr-publish-guard.sh"
SKILL_DIRS = ("build", "legacy", "review")
BLOCK = re.compile(
    r"^(?P<begin>(?:<!--|#) shared:begin (?P<name>\S+)[^\n]*\n)"
    r"(?P<body>.*?)"
    r"(?P<end>^(?:<!--|#) shared:end (?P=name)\b[^\n]*$)",
    re.M | re.S,
)


def main() -> int:
    check = "--check" in sys.argv[1:]
    stale, errors, used = [], [], set()

    for folder in SKILL_DIRS:
        for path in sorted((ROOT / folder).rglob("*.md")):
            text = path.read_text(encoding="utf-8")
            rel = path.relative_to(ROOT)
            matches = list(BLOCK.finditer(text))
            for marker in ("begin", "end"):
                if len(re.findall(rf"^(?:<!--|#) shared:{marker} ", text, re.M)) != len(matches):
                    errors.append(f"{rel}: unpaired shared:{marker} marker")
            for m in matches:
                used.add(m["name"])
                if not (SHARED / m["name"]).is_file():
                    errors.append(f"{rel}: shared/{m['name']} does not exist")
            if errors:
                continue
            new = BLOCK.sub(
                lambda m: m["begin"] + (SHARED / m["name"]).read_text(encoding="utf-8") + m["end"], text
            )
            if new != text:
                stale.append(str(rel))
                if not check:
                    path.write_text(new, encoding="utf-8")

        for hook in sorted((ROOT / folder).rglob(f"hooks/{GUARD}")):
            used.add(GUARD)
            if hook.read_bytes() != (SHARED / GUARD).read_bytes():
                stale.append(str(hook.relative_to(ROOT)))
                if not check:
                    shutil.copyfile(SHARED / GUARD, hook)

    for source in sorted(p.name for p in SHARED.iterdir() if p.name != "README.md"):
        if source not in used:
            errors.append(f"shared/{source} is not used by any skill")

    for e in errors:
        print(f"ERROR {e}")
    for s in stale:
        print(f"{'STALE' if check else 'updated'} {s}")
    if errors or (check and stale):
        return 1
    if not stale:
        print("All copies match shared/.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

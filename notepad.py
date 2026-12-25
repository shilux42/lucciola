#!/usr/bin/env python3
"""The desk's notepad. You write and correct whenever you like; the assistant takes a snapshot when it finishes a job.
No AI and no open ports: the page drops the sheet into its own Firefox's download folder (in memory), and from there it moves to
~/.local/state/lucciola/notepad, readable only by you.

    notepad.py peek    print the new lines without taking them
    notepad.py take    print them and mark them as taken: the page removes them from the sheet. If you are typing right now, it waits (exit code 3)

A line that was taken and then corrected on the sheet stays there and counts as new.
"""
import fcntl
import json
import os
import sys
import time
from pathlib import Path

INBOX = Path(os.environ.get("NOTEPAD_INBOX") or Path(os.environ.get("XDG_RUNTIME_DIR", "/tmp")) / "lucciola/inbox")
HOME = Path(os.environ.get("NOTEPAD_HOME") or Path.home() / ".local/state/lucciola/notepad")
QUIET, KEPT = 10, 200      # seconds without typing before a snapshot; how many snapshots to keep
EMPTY = {"at": 0, "text": "", "seen": 0}


def lock():
    HOME.mkdir(parents=True, exist_ok=True, mode=0o700)
    f = open(os.open(HOME / ".lock", os.O_WRONLY | os.O_CREAT, 0o600), "w")
    fcntl.flock(f, fcntl.LOCK_EX)
    return f


def write(file, text):
    tmp = file.with_suffix(".tmp")
    with open(os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w", encoding="utf-8") as f:
        f.write(text)
    tmp.replace(file)


def load(name, empty):
    try:
        return json.loads((HOME / name).read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return empty


def valid(d):
    return isinstance(d, dict) and isinstance(d.get("text"), str) and all(type(d.get(k)) is int for k in ("at", "seen"))


def collect():
    """Bring home the newest sheet from the inbox. A half-written file is left for the next round."""
    sheet = load("sheet.json", EMPTY)
    done = []
    for f in INBOX.glob("notepad*.json") if INBOX.is_dir() else []:
        try:
            d = json.loads(f.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        done.append(f)
        if valid(d) and d["at"] > sheet["at"]:
            sheet = {k: d[k] for k in EMPTY}
    if done:
        write(HOME / "sheet.json", json.dumps(sheet, ensure_ascii=False))     # save first, then empty the inbox
        for f in done:
            f.unlink(missing_ok=True)
    return sheet


def new_lines(sheet, taken):
    """The lines on the sheet, minus those already taken that the page has not removed yet."""
    lines = [r.strip() for r in sheet["text"].split("\n") if r.strip()]
    for t in taken:
        if t["n"] > sheet["seen"]:
            for r in t["lines"]:
                if r in lines:
                    lines.remove(r)
    return lines


def for_page():
    with lock():
        return {**collect(), "taken": load("taken.json", [])[-20:]}


def main(args):
    if args not in (["peek"], ["take"]):
        sys.exit(__doc__)
    with lock():
        sheet, taken = collect(), load("taken.json", [])
        lines = new_lines(sheet, taken)
        if not lines:
            print("Notepad: nothing new.")
            return
        if args == ["take"]:
            if time.time() - sheet["at"] / 1000 < QUIET:
                print("Someone is typing: try again shortly.")
                sys.exit(3)
            taken.append({"n": max([sheet["seen"]] + [t["n"] for t in taken]) + 1, "at": int(time.time()), "lines": lines})
            write(HOME / "taken.json", json.dumps(taken[-KEPT:], ensure_ascii=False))
        print("\n".join("- " + r for r in lines))


if __name__ == "__main__":
    main(sys.argv[1:])

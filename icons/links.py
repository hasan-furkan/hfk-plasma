#!/usr/bin/env python3
"""links.py <icon set folder> [breeze folder]  - makes the links of an icon set of ours where the set is installed.

The repository holds only drawn files. This adds:
 - the other names of each drawing (folder-text -> folder-documents.png), as listed in src/kinds.py;
 - breeze/<size>/: names of the installed Breeze Dark that Qt would otherwise shorten to one of ours (see breeze_links).
Breeze is <breeze folder> or the first icons/breeze-dark in XDG_DATA_DIRS. Without one only the first kind is made.
Run it again at any time, for example after an update of Breeze: right links stay, stale ones go, real files and links of others are never touched.
What it made stands in .links of the set; for a set from before there was such a list, our own names and breeze/ count as made here.
Needs only Python. Exit code 0 = links made (also without Breeze), 1 = not an icon set of ours or no Breeze in the folder named."""
import json, os, sys
sys.dont_write_bytecode = True   # the program may run from a checkout: leave no __pycache__ in it
sys.path.insert(0, os.path.join(os.path.dirname(os.path.realpath(__file__)), "src"))
from kinds import APPS, EMBLEMS, FOLDERS, TRASH, TYPES

SIZES = (16, 22, 24, 32, 48, 64)   # of Breeze; make.py writes the same into index.theme
MEDIA = ("text", "image", "audio", "video", "font", "package")
NAMES = {"places": [names for _, names in FOLDERS.values()] + list(TRASH.values()), "apps": [APPS],
         "emblems": list(EMBLEMS.values()), "mimetypes": [names.split() for _, names in TYPES.values()]}

def find_breeze():
    for d in (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":"):
        p = os.path.join(d, "icons", "breeze-dark")
        if os.path.isabs(d) and os.path.isdir(p): return p

def alias_links(out):
    "{path in the set: target} for the other names of each drawing"
    want = {}
    for context, groups in NAMES.items():
        for size in os.listdir(os.path.join(out, context)) if os.path.isdir(os.path.join(out, context)) else ():
            for first, *others in groups:
                for ext in (".png", ".svg"):
                    if os.path.isfile(os.path.join(out, context, size, first + ext)):
                        for n in others: want[os.path.join(context, size, n + ext)] = first + ext
    return want

def breeze_links(own, root):
    """Qt shortens a name it does not find (audio-volume-high -> audio-volume -> audio -> audio-x-generic, folder-new -> folder) in our set
    before it asks the inherited one, so a loudspeaker became a sound file. Every name of Breeze that would end that way, except file types, gets a link."""
    files, types = {}, set()
    for context in sorted(os.listdir(root)):
        for size in SIZES:
            d = os.path.join(root, context, str(size))
            for f in os.listdir(d) if os.path.isdir(d) else ():
                n, ext = os.path.splitext(f)
                if ext != ".svg": continue
                if context == "mimetypes": types.add(n)
                else: files.setdefault(n, {}).setdefault(size, os.path.join(d, f))
    def shortened(n):
        parts = n.split("-")
        return any("-".join(parts[:k]) in own for k in range(1, len(parts))) or parts[0] in MEDIA and parts[0] + "-x-generic" in own
    return {os.path.join("breeze", str(size), n + ".svg"): path for n, sizes in files.items() if n not in own and n not in types and shortened(n) for size, path in sizes.items()}

def make(out, breeze=None):
    """returns (links of our names, links to Breeze, how many had to be changed)"""
    want = alias_links(out); names = lambda paths: {os.path.splitext(os.path.basename(p))[0] for p in paths}
    drawn = [f for d, _, fs in os.walk(out) for f in fs if not os.path.islink(os.path.join(d, f))]
    more = breeze_links(names(drawn) | names(want), os.path.abspath(breeze)) if breeze else {}
    ours = len(want); want.update(more); changed = 0; note = os.path.join(out, ".links")
    try:
        with open(note, encoding="utf-8") as f: before = json.load(f)
    except (OSError, ValueError):
        before = {}; known = {context: {n for group in groups for n in group} for context, groups in NAMES.items()}
        for d, _, fs in os.walk(out):
            for f in fs:
                p = os.path.join(d, f); r = os.path.relpath(p, out); top = r.split(os.sep)[0]
                if os.path.islink(p) and (top == "breeze" or os.path.splitext(f)[0] in known.get(top, ())): before[r] = os.readlink(p)
    for r, target in before.items():
        p = os.path.join(out, r)
        if want.get(r) != target and os.path.islink(p) and os.readlink(p) == target: os.remove(p); changed += 1
    for p, target in want.items():
        p = os.path.join(out, p)
        if os.path.lexists(p): continue
        os.makedirs(os.path.dirname(p), exist_ok=True); os.symlink(target, p); changed += 1
    with open(note, "w", encoding="utf-8") as f: json.dump(want, f)
    return ours, len(more), changed

if __name__ == "__main__":
    if len(sys.argv) not in (2, 3): sys.exit(__doc__)
    out, breeze = sys.argv[1], sys.argv[2] if len(sys.argv) == 3 else find_breeze()
    index = os.path.join(out, "index.theme")
    if not os.path.isfile(index) or "\nName=hfk-" not in open(index, encoding="utf-8").read(): sys.exit(f"{out} is not an icon set of ours; not touching it")
    if len(sys.argv) == 3 and not os.path.isdir(breeze): sys.exit(f"no such folder: {breeze}")
    ours, theirs, changed = make(out, breeze)
    print(f"{ours} own names, {theirs} links to {breeze or 'Breeze (not found: icons that are not ours may show a wrong picture)'}, {changed} changed")

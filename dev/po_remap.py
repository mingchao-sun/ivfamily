"""Reuses translations after a msgid changed only in letter case (Title Case rework): python dev/po_remap.py <old.po> <new.po>"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import po_io
old_h, old = po_io.read(sys.argv[1]); h, new = po_io.read(sys.argv[2])
low = {}
for e in old:
    if e["msgstr"]:
        low.setdefault(e["msgid"].lower(), e["msgstr"])
n = 0
for e in new:
    if not e["msgstr"] and e["msgid"].lower() in low:
        e["msgstr"] = low[e["msgid"].lower()]; n += 1
po_io.write(sys.argv[2], h, new)
print(sys.argv[2], "filled", n, "of", sum(1 for e in new if not e["msgstr"]) + n)

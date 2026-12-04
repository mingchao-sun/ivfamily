"""Adds the xl() strings of R/*.R to the catalogues (jmvtools::i18nUpdate only sees the yaml files):
python dev/po_rcode.py <old.po> <cat.po>  - entries of the old catalogue marked 'R code' that are still used come back with their translation;
strings used by xl() that are in neither catalogue are added empty.  The strings are listed in dev/xl_strings.txt."""
import sys, os, re, glob
bs = chr(92)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import po_io
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
used = []
for f in sorted(glob.glob("R/*.R")):
    if f.endswith(".h.R") or f.endswith("00jmv.R"):
        continue
    txt = open(f, encoding="utf-8").read()
    for m in re.finditer("xl" + bs + "(" + bs + "s*" + bs + chr(34) + "((?:[^" + bs + chr(34) + bs + bs + "]|" + bs + bs + ".)*)" + bs + chr(34), txt):
        s = po_io._unq(m.group(1))
        if s not in used:
            used.append(s)
old_h, old = po_io.read(sys.argv[1]); h, cur = po_io.read(sys.argv[2])
oldm = {e["msgid"]: e["msgstr"] for e in old}
have = {e["msgid"] for e in cur}
added = 0
for s in used:
    if s not in have:
        cur.append({"refs": ["R code"], "msgid": s, "msgstr": oldm.get(s, "")}); added += 1
po_io.write(sys.argv[2], h, cur)
open("dev/xl_strings.txt", "w", encoding="utf-8").write("\n".join(used) + "\n")
print(sys.argv[2], "xl strings", len(used), "added", added, "untranslated", sum(1 for e in cur if not e["msgstr"]))

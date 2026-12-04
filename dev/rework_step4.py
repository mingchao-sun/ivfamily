"""Step 4 of the library-audit rework: exact clearWith, Title Case, Plots box, enable, refs url, versions.
Run from anywhere:  python dev/rework_step4.py
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rework_yaml as ry   # also changes the working directory to the module folder

SMALL = {"a", "an", "the", "of", "in", "on", "for", "to", "and", "or", "by", "with", "at", "from", "against", "as", "per", "is", "be"}


def title_case(s):
    if not isinstance(s, str) or not s or s.startswith("delta (") or s == "delta":
        return s
    # keep parenthesised parts and bracketed parts as they are
    parts = re.split(r"(\([^)]*\)|\[[^\]]*\])", s)
    out = []
    first = True
    for part in parts:
        if part.startswith("(") or part.startswith("["):
            out.append(part)
            continue
        words = part.split(" ")
        for i, w in enumerate(words):
            core = re.sub(r"^[^A-Za-z]+", "", w).rstrip(":,;.")
            if core and core.isalpha() and core.islower() and (first and i == 0 or core not in SMALL) and len(core) > 0:
                w = w.replace(core, core[0].upper() + core[1:], 1)
            if w:
                first = False
            words[i] = w
        out.append(" ".join(words))
    return "".join(out)


# ---- clearWith additions (names of options that really change the item) ---------------------------------------------------------------------
ADD = {
    "iv": {"ols": ["level", "showOls"], "first": ["showFirst"]},
    "ivcmp": {"cmpPlot": ["plot"]},
    "ivfirst": {"reduced": ["showReduced"]},
    "ivlate": {"shares": ["vce", "small"]},
    "ivmte": {"mtePlot": ["plot"], "psPlot": ["plot"]},
    "ivover": {"overid": ["suspects", "endogTest"], "ctest": ["endogTest", "showEach"], "endog": ["suspects"], "each": ["suspects", "endogTest", "showEach"]},
    "ivplaus": {"plausPlot": ["delta", "ltzMean", "ltzSd", "plot"]},
    "ivweak": {"pPlot": ["nullValue", "plot"]},
}

URLS = {
    "stockwatson2019": "https://www.worldcat.org/isbn/9780134461991",
    "angristpischke2009": "https://www.worldcat.org/isbn/9780691120355",
    "baum2007": "https://doi.org/10.1177/1536867X0700700402",
    "fuller1977": "https://doi.org/10.2307/1912683",
    "hansen1982": "https://doi.org/10.2307/1912775",
    "akm2019": "https://doi.org/10.1093/qje/qjz025",
    "bhj2022": "https://doi.org/10.1093/restud/rdab030",
    "gpss2020": "https://doi.org/10.1257/aer.20181047",
    "shiftsharese": "https://cran.r-project.org/package=ShiftShareSE",
    "heckmanvytlacil2005": "https://doi.org/10.1111/j.1468-0262.2005.00594.x",
    "andresen2018": "https://doi.org/10.1177/1536867X1801800108",
}

for n in ry.names():
    # -- a.yaml: version, Title Case option titles
    a = ry.load("jamovi/%s.a.yaml" % n)
    a["version"] = "1.0.0"

    def tc_opts(node):
        if isinstance(node, dict):
            if "title" in node:
                node["title"] = title_case(node["title"])
            for k, v in node.items():
                if k in ("options",) and isinstance(v, list):
                    for o in v:
                        tc_opts(o)
    for o in a["options"]:
        tc_opts(o)
    a["menuTitle"] = title_case(a.get("menuTitle"))
    a["title"] = title_case(a.get("title"))
    ry.dump("jamovi/%s.a.yaml" % n, a)

    # -- r.yaml: clearWith, Title Case of item titles (not of column titles)
    r = ry.load("jamovi/%s.r.yaml" % n)
    r["title"] = title_case(r.get("title"))
    for it in r["items"]:
        it["title"] = title_case(it.get("title"))
        extra = ADD.get(n, {}).get(it["name"], [])
        if extra:
            cw = it.setdefault("clearWith", [])
            for e in extra:
                if e not in cw:
                    cw.append(e)
    ry.dump("jamovi/%s.r.yaml" % n, r)

    # -- u.yaml: Title Case labels, Plots box, enable
    u = ry.load("jamovi/%s.u.yaml" % n)
    u["title"] = title_case(u.get("title"))

    def fix_u(node):
        if isinstance(node, dict):
            if "label" in node:
                node["label"] = title_case(node["label"])
            ch = node.get("children")
            if isinstance(ch, list):
                for c in ch:
                    fix_u(c)
        elif isinstance(node, list):
            for c in node:
                fix_u(c)
    fix_u(u)
    kids = u["children"]
    newkids = []
    plots = []
    for c in kids:
        if c.get("type") == "CollapseBox" and isinstance(c.get("children"), list):
            keep = [x for x in c["children"] if x.get("name") != "plot"]
            gone = [x for x in c["children"] if x.get("name") == "plot"]
            if gone:
                plots += gone
                if keep:
                    c["children"] = keep
                    newkids.append(c)
                continue
        newkids.append(c)
    if plots:
        newkids.append({"type": "CollapseBox", "label": "Plots", "collapsed": True, "children": plots})
    u["children"] = newkids
    for c in newkids:
        for x in c.get("children", []) if isinstance(c, dict) else []:
            if n == "ivplaus" and x.get("name") == "ltzMean":
                x["enable"] = "(ltzSd > 0)"
    ry.dump("jamovi/%s.u.yaml" % n, u)

# -- refs: add url
p = "jamovi/00refs.yaml"
s = open(p, encoding="utf-8").read()
for k, url in URLS.items():
    m = re.search(r"(\n    %s:\n(?:        .*\n)+)" % re.escape(k), s)
    assert m, k
    blk = m.group(1)
    if "url:" not in blk:
        s = s.replace(blk, blk + "        url: '%s'\n" % url, 1)
open(p, "w", encoding="utf-8", newline="\n").write(s)
print("done")

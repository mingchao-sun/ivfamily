"""Structured edits of the analysis yaml files (jamovi/<name>.{a,r,u}.yaml) for the library audit points.
The yaml files are the source of truth now (gen_iv.py and gen_mte.py produced them originally and are kept only as history).
Run from the module folder:  python dev/rework_yaml.py <step> ...   with step in: docs
"""
import glob, os, sys
import yaml

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))


class Dumper(yaml.SafeDumper):
    pass


def _str(d, s):
    if "\n" in s:
        return d.represent_scalar("tag:yaml.org,2002:str", s, style="|")
    if s in ("1.0", "1.1", "1.2", "0.1.0", "1.0.0", "3.0") or s.replace(".", "").isdigit():
        return d.represent_scalar("tag:yaml.org,2002:str", s, style="'")
    return d.represent_scalar("tag:yaml.org,2002:str", s)


Dumper.add_representer(str, _str)


def load(p):
    return yaml.safe_load(open(p, encoding="utf-8").read())


def dump(p, data):
    text = yaml.dump(data, Dumper=Dumper, sort_keys=False, allow_unicode=True, default_flow_style=False, width=1000)
    open(p, "w", encoding="utf-8", newline="\n").write(text)


def names():
    return sorted(os.path.basename(p)[:-7] for p in glob.glob("jamovi/*.a.yaml"))


def walk(node, fn):
    """Applies fn to every dict of a nested structure; fn may return a replacement list for list entries."""
    if isinstance(node, dict):
        for v in node.values():
            walk(v, fn)
    elif isinstance(node, list):
        for v in node:
            walk(v, fn)
    fn(node)


def step_docs():
    for n in names():
        a = load("jamovi/%s.a.yaml" % n)
        a["options"] = [o for o in a["options"] if o["name"] not in ("showHelp", "showGuide")]
        dump("jamovi/%s.a.yaml" % n, a)
        r = load("jamovi/%s.r.yaml" % n)
        r["items"] = [i for i in r["items"] if i["name"] not in ("guide", "helpText")]
        dump("jamovi/%s.r.yaml" % n, r)
        u = load("jamovi/%s.u.yaml" % n)

        def drop_output(node):
            if isinstance(node, dict) and isinstance(node.get("children"), list):
                node["children"] = [c for c in node["children"]
                                    if not (isinstance(c, dict) and c.get("type") == "CollapseBox" and c.get("label") == "Output")]
        walk(u, drop_output)
        dump("jamovi/%s.u.yaml" % n, u)
        print(n, "docs step done")


if __name__ == "__main__":
    for s in sys.argv[1:]:
        globals()["step_" + s]()

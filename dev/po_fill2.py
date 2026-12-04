import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import po_io

PM = "±"
JA = {"Delta (Direct Effect Within %sdelta)" % PM: "delta（直接効果は ±delta の範囲内）",
      "Direct Effect of Each Instrument Within %sDelta" % PM: "各操作変数の直接効果は ±delta の範囲内",
      "Union of Confidence Intervals for Direct Effects Within %sDelta" % PM: "直接効果が ±delta の範囲内にあるときの信頼区間の和集合"}
ZH = {"Delta (Direct Effect Within %sdelta)" % PM: "delta（直接效应在 ±delta 范围内）",
      "Direct Effect of Each Instrument Within %sDelta" % PM: "每个工具变量的直接效应在 ±delta 范围内",
      "Union of Confidence Intervals for Direct Effects Within %sDelta" % PM: "直接效应在 ±delta 范围内时的置信区间并集"}
for path, tr in (("jamovi/i18n/ja.po", JA), ("jamovi/i18n/zh_Hans.po", ZH)):
    h, es = po_io.read(path)
    for e in es:
        if not e["msgstr"] and e["msgid"] in tr:
            e["msgstr"] = tr[e["msgid"]]
    po_io.write(path, h, es)
    print(path, sum(1 for e in es if not e["msgstr"]), "untranslated")

"""Fills the strings that have no translation yet (names of data sets, estimator names, one word labels). Run from the module folder."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import po_io

SAME = ["2SLS", "delta", "df", "df1", "df2", "Fuller", "IV", "k-class", "LIML", "Logit", "MTE", "OLS", "t (AKM)", "t / z"]
JA = {
    "Cigarette demand (Stock and Watson)": "たばこの需要（Stock and Watson）",
    "College distance and wages": "大学までの距離と賃金",
    "Family size and labour supply (Angrist and Evans)": "家族の人数と労働供給（Angrist and Evans）",
    "Plots": "プロット",
    "Simulated schooling choice (marginal treatment effects)": "シミュレーションデータ：進学の選択（限界処置効果）",
    "Simulated shift-share design": "シミュレーションデータ：シフトシェア・デザイン",
    "Simulated two endogenous regressors": "シミュレーションデータ：内生変数が2つ",
    "Simulated weak instruments": "シミュレーションデータ：弱い操作変数",
}
ZH = {
    "Cigarette demand (Stock and Watson)": "香烟需求（Stock and Watson）",
    "College distance and wages": "大学距离与工资",
    "Family size and labour supply (Angrist and Evans)": "家庭规模与劳动供给（Angrist and Evans）",
    "Plots": "图形",
    "Simulated shift-share design": "模拟数据：移动份额设计",
    "Simulated schooling choice (marginal treatment effects)": "模拟数据：升学选择（边际处理效应）",
    "Simulated two endogenous regressors": "模拟数据：两个内生回归元",
    "Simulated weak instruments": "模拟数据：弱工具变量",
}
for path, tr in (("jamovi/i18n/ja.po", JA), ("jamovi/i18n/zh_Hans.po", ZH)):
    h, es = po_io.read(path)
    for e in es:
        if not e["msgstr"]:
            e["msgstr"] = e["msgid"] if e["msgid"] in SAME else tr.get(e["msgid"], "")
    po_io.write(path, h, es)
    print(path, "untranslated:", [e["msgid"] for e in es if not e["msgstr"]])

"""Summarize the deterministic strategies.gd output. No user telemetry."""
import csv
import statistics
import sys
from collections import Counter, defaultdict


def percent(n, d):
    return f"{100*n/d:.1f}%" if d else "–"


def summarize(rows):
    victories = sum(r["outcome"] == "VICTORY" for r in rows)
    entries = [int(r["entry"]) for r in rows if int(r["entry"])]
    return [len(rows), percent(victories, len(rows)), percent(len(entries), len(rows)),
            statistics.median(entries) if entries else "–",
            percent(sum(x < 2 for x in entries), len(entries)),
            percent(sum(r["route"] == r["plan"] for r in rows), len(rows)),
            round(statistics.mean(int(r["shots"]) for r in rows), 2)]


def table(rows, key):
    groups = defaultdict(list)
    for row in rows:
        groups[row[key]].append(row)
    print("|", key, "| Runs | Sieg | Boss erreicht | Median Schläge bei Eintritt | Unter 2 | Routenziel erreicht | Ø Schläge |")
    print("|---|---:|---:|---:|---:|---:|---:|---:|")
    for group, values in sorted(groups.items()):
        print("|", group or "Kein Ausgang", "|", " | ".join(map(str, summarize(values))), "|")
    print()


if __name__ == "__main__":
    with open(sys.argv[1], encoding="utf-8") as source:
        data = list(csv.DictReader(source))
    runs = Counter((r["seed"], r["profile"], r["gear"], r["plan"]) for r in data)
    assert len(runs) == len(data) == len({r["seed"] for r in data}) * 28
    assert all(r["outcome"] in {"VICTORY", "DEFEAT"} for r in data)
    for key in ("profile", "gear", "plan", "route"):
        table(data, key)
    if len(sys.argv) > 2:
        with open(sys.argv[2], encoding="utf-8") as source:
            direct = list(csv.DictReader(source))
        assert len(direct) * 28 == len(data) * 8
        print("### Kontrolllauf ohne Zusatzbande bei geplantem Shopbesuch\n")
        print("| Profil | Shop mit wechselnder Bande | Shop ohne Zusatzbande | Sieg ohne Zusatzbande |")
        print("|---|---:|---:|---:|")
        for name in sorted({r["profile"] for r in direct}):
            before = [r for r in data if r["profile"] == name and r["plan"] == "shop"]
            after = [r for r in direct if r["profile"] == name]
            assert [(r["seed"], r["gear"]) for r in before] == [(r["seed"], r["gear"]) for r in after]
            print("|", name, "|", summarize(before)[5], "|", summarize(after)[5], "|", summarize(after)[1], "|")

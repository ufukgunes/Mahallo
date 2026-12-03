"""Aylık görsel üretim harcaması: özet ve bütçe yardımcıları.

Kullanım: python tools/art/budget.py [--root <proje klasörü>]
"""
import argparse
import datetime
import json
import os
import pathlib
import sys

from dotenv import load_dotenv

import rootdir
from rootdir import ROOT

LOG = ROOT / "art" / "log.jsonl"
PRICES = pathlib.Path(__file__).with_name("prices.json")
WARN_RATIO = 0.8

load_dotenv(ROOT / ".env")


def price_for(model: str) -> float:
    """Bir modelin görsel başı tahmini fiyatı (USD)."""
    prices = json.loads(PRICES.read_text(encoding="utf-8"))
    if model in prices.get("models", {}):
        return float(prices["models"][model])
    for key, value in prices.get("match", {}).items():
        if key in model:
            return float(value)
    return float(prices["default"])


def budget_usd() -> float:
    return float(os.environ.get("MONTHLY_BUDGET_USD") or 10)


def month_entries(month: str | None = None) -> list[dict]:
    """Verilen ayın (YYYY-MM, varsayılan: bu ay) log satırları."""
    month = month or datetime.datetime.now().strftime("%Y-%m")
    if not LOG.exists():
        return []
    entries = []
    for line in LOG.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        entry = json.loads(line)
        if str(entry.get("time", "")).startswith(month):
            entries.append(entry)
    return entries


def month_spend(month: str | None = None) -> float:
    return sum(float(e.get("est_cost_usd", 0)) for e in month_entries(month))


def append_log(entry: dict) -> None:
    LOG.parent.mkdir(parents=True, exist_ok=True)
    with LOG.open("a", encoding="utf-8") as f:
        f.write(json.dumps(entry, ensure_ascii=False) + "\n")


def main() -> None:
    sys.stdout.reconfigure(errors="replace")
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--root", help=rootdir.HELP)
    p.parse_args()
    entries = month_entries()
    by_model: dict[str, list[float]] = {}
    errors = 0
    for e in entries:
        if e.get("status") == "error":
            errors += 1
        stats = by_model.setdefault(e.get("model", "?"), [0, 0.0])
        stats[0] += len(e.get("outputs", []))
        stats[1] += float(e.get("est_cost_usd", 0))
    total = sum(s[1] for s in by_model.values())
    budget = budget_usd()

    print(f"Ay: {datetime.datetime.now():%Y-%m}")
    print(f"Çalıştırma: {len(entries)} (hatalı: {errors})")
    for model, (count, cost) in sorted(by_model.items()):
        print(f"  {model}: {count} görsel, ~${cost:.2f}")
    print(f"Tahmini harcama: ~${total:.2f} / ${budget:.2f} bütçe")
    if budget > 0 and total >= budget * WARN_RATIO:
        print(f"UYARI: Bütçenin %{total / budget * 100:.0f}'i kullanıldı.")


if __name__ == "__main__":
    main()

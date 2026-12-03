"""Gemini görsel modeliyle Mahallo varlığı üretir (yalnızca geliştirme aracı).

Kullanım:
  python tools/art/generate.py --prompt-file art/prompts/bakery/simit.md \
      --out art/raw/bakery/simit [--ref art/refs/x.png] [--n 2] [--aspect 1:1] [--pro] [--dry-run]
"""
import argparse
import datetime
import hashlib
import os
import pathlib
import sys

from dotenv import load_dotenv

import budget
import rootdir
from rootdir import ROOT

MAX_N = 4
MAX_REFS = 3

load_dotenv(ROOT / ".env")


def style_prefix() -> str:
    text = (ROOT / "art" / "STYLE.md").read_text(encoding="utf-8")
    block = text.split("## Prompt öneki", 1)[1].split("\n## ", 1)[0]
    return block.strip()


def main() -> None:
    sys.stdout.reconfigure(errors="replace")
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--prompt-file", required=True)
    p.add_argument("--out", required=True, help="çıktı yolu öneki, ör. art/raw/bakery/simit")
    p.add_argument("--ref", action="append", default=[], help=f"referans görsel (en fazla {MAX_REFS})")
    p.add_argument("--n", type=int, default=1, help=f"görsel sayısı (en fazla {MAX_N})")
    p.add_argument("--aspect", default="1:1")
    p.add_argument("--pro", action="store_true", help="pahalı Pro modeli kullan")
    p.add_argument("--dry-run", action="store_true")
    p.add_argument("--root", help=rootdir.HELP)
    a = p.parse_args()

    n = max(1, min(a.n, MAX_N))
    refs = a.ref[:MAX_REFS]
    env_name = "IMAGE_MODEL_PRO" if a.pro else "IMAGE_MODEL"
    model = os.environ.get(env_name, "").strip()
    if not model:
        sys.exit(f"{env_name} boş. Önce tools/art/list_models.py çalıştır ve .env dosyasını doldur.")

    prompt = style_prefix() + "\n\n" + pathlib.Path(a.prompt_file).read_text(encoding="utf-8").strip()
    unit = budget.price_for(model)
    est = unit * n
    spent = budget.month_spend()
    limit = budget.budget_usd()

    print(f"Model: {model}")
    print(f"Tahmini maliyet: {n} x ${unit:.3f} = ${est:.2f} (bu ay: ~${spent:.2f} / ${limit:.2f})")
    if a.dry_run:
        print("--- birleşmiş prompt ---")
        print(prompt)
        if refs:
            print("--- referanslar ---")
            print("\n".join(refs))
        return
    if spent + est > limit:
        sys.exit("DURDU: Bu istek aylık bütçeyi aşıyor. MONTHLY_BUDGET_USD değerini ya da --n sayısını gözden geçir.")

    key = os.environ.get("GEMINI_API_KEY", "").strip()
    if not key:
        sys.exit("GEMINI_API_KEY boş. Anahtarı proje kökündeki .env dosyasına yaz.")

    from google import genai
    from google.genai import types
    from PIL import Image

    entry = {
        "time": datetime.datetime.now().isoformat(timespec="seconds"),
        "model": model,
        "prompt_file": a.prompt_file,
        "prompt_sha256": hashlib.sha256(prompt.encode("utf-8")).hexdigest(),
        "refs": refs,
        "aspect": a.aspect,
        "outputs": [],
        "est_cost_usd": 0.0,
        "status": "ok",
    }
    error = None
    try:
        client = genai.Client(api_key=key)
        ref_images = [Image.open(r) for r in refs]
        for i in range(n):
            resp = client.models.generate_content(
                model=model,
                contents=[prompt, *ref_images],
                config=types.GenerateContentConfig(
                    response_modalities=["IMAGE"],
                    image_config=types.ImageConfig(aspect_ratio=a.aspect),
                ),
            )
            candidates = resp.candidates or []
            parts = (candidates[0].content.parts or []) if candidates and candidates[0].content else []
            images = [pt.inline_data.data for pt in parts if getattr(pt, "inline_data", None)]
            if not images:
                reason = candidates[0].finish_reason if candidates else getattr(resp, "prompt_feedback", None)
                raise RuntimeError(f"Model görsel döndürmedi (güvenlik filtresi olabilir): {reason}")
            ts = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
            for data in images:
                path = pathlib.Path(f"{a.out}_{ts}_{i}.png")
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(data)
                entry["outputs"].append(path.as_posix())
    except Exception as exc:  # kota, güvenlik filtresi, ağ
        error = str(exc).replace(key, "***")
        entry["status"] = "error"
        entry["error"] = error[:500]

    entry["est_cost_usd"] = round(unit * len(entry["outputs"]), 4)
    budget.append_log(entry)
    if entry["outputs"]:
        print("\n".join(entry["outputs"]))
    if error:
        sys.exit(f"HATA: {error}")


if __name__ == "__main__":
    main()

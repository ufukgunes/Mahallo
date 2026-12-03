"""Gemini API'de kullanılabilen görsel modellerini listeler.

Kullanım: python tools/art/list_models.py [--all]
"""
import os
import pathlib
import sys

from dotenv import load_dotenv
from google import genai

ROOT = pathlib.Path(__file__).resolve().parents[2]
load_dotenv(ROOT / ".env")


def main() -> None:
    sys.stdout.reconfigure(errors="replace")
    key = os.environ.get("GEMINI_API_KEY")
    if not key:
        sys.exit("GEMINI_API_KEY boş. Anahtarı proje kökündeki .env dosyasına yaz.")
    show_all = "--all" in sys.argv
    client = genai.Client(api_key=key)
    try:
        models = list(client.models.list())
    except Exception as exc:  # ağ, kota, geçersiz anahtar
        sys.exit(f"Model listesi alınamadı: {str(exc).replace(key, '***')}")
    for m in sorted(models, key=lambda m: m.name or ""):
        name = (m.name or "").removeprefix("models/")
        if not show_all and "image" not in name.lower():
            continue
        tag = " [preview]" if "preview" in name.lower() else ""
        actions = ", ".join(m.supported_actions or [])
        print(f"{name}{tag}\n    {m.display_name or ''} | {actions}")


if __name__ == "__main__":
    main()

"""Mahallo testlerini çalıştırır (API çağrısı yok, masrafsız).

    python tools/tests/run.py                    # hepsi, penceresiz
    python tools/tests/run.py toys night         # yalnızca seçilenler
    python tools/tests/run.py --shots build/shots  # pencereli: ekran görüntüsü de alır
    python tools/tests/run.py -v                 # testlerin bütün çıktısını göster

Her test (test_*.gd) oyunu Godot ile gerçekten açar, dokunma ve fare olayları gönderir ve
sonucu denetler. Ayrıca "game/ içinde ağ kodu yok" kuralı taranır. Bir denetim bile
başarısızsa çıkış kodu 1 olur.

Godot şu sırayla aranır: --godot, GODOT ortam değişkeni, PATH içindeki "godot", Windows'ta
WinGet kurulumu. Bilgisayardaki oyun kaydı (save.json) testlerden önce kenara alınır ve
sonunda geri konur.
"""
import argparse
import glob
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = pathlib.Path(__file__).resolve().parents[2]
GAME = ROOT / "game"
TESTS = pathlib.Path(__file__).resolve().parent
OVERRIDE = GAME / "override.cfg"
SAVE_FILES = ("save.json", "save.json.bak", "save.json.tmp")
TIMEOUT = 300  # sn, test başına
# Uygulama çalışırken hiçbir ağ çağrısı yapılmaz (CLAUDE.md, değişmez kural 1).
NETWORK = re.compile(r"http|websocket|StreamPeerTCP|StreamPeerTLS|PacketPeer|TCPServer|UDPServer|ENet|MultiplayerPeer|WebRTC|OS\.shell_open", re.IGNORECASE)
NETWORK_FILES = ("*.gd", "*.tscn", "*.tres", "*.cfg", "project.godot")
# Pencereli çalıştırmada pencere ekranın dışında açılır ve odağı almaz.
OFFSCREEN = "[display]\n\nwindow/size/no_focus=true\nwindow/size/initial_position_type=0\nwindow/size/initial_position=Vector2i(-6000, -6000)\n"


def find_godot(given: str | None) -> str:
    candidates = [given, os.environ.get("GODOT"), shutil.which("godot"), shutil.which("godot4")]
    local = os.environ.get("LOCALAPPDATA")
    if local:
        candidates += sorted(glob.glob(os.path.join(local, "Microsoft", "WinGet", "Packages", "GodotEngine.GodotEngine_*", "Godot_v4*_console.exe")), reverse=True)
    for c in candidates:
        if c and pathlib.Path(c).exists():
            return str(c)
    sys.exit("Godot bulunamadı. --godot ile yolunu verin ya da GODOT ortam değişkenini ayarlayın.")


def godot(exe: str, args: list[str], timeout: int) -> tuple[int | None, str]:
    """Godot'yu çalıştırır; (çıkış kodu ya da zaman aşımında None, çıktı) döner."""
    try:
        p = subprocess.run([exe, "--path", str(GAME), *args], capture_output=True, timeout=timeout)
        return p.returncode, (p.stdout + p.stderr).decode("utf-8", "replace")
    except subprocess.TimeoutExpired as e:
        return None, ((e.stdout or b"") + (e.stderr or b"")).decode("utf-8", "replace")


def user_dir(exe: str) -> pathlib.Path:
    code, out = godot(exe, ["--headless", "--script", str(TESTS / "userdir.gd")], 60)
    m = re.search(r"^USERDIR=(.+)$", out, re.MULTILINE)
    if not m:
        sys.exit("Godot'nun kayıt klasörü öğrenilemedi:\n" + out)
    return pathlib.Path(m.group(1).strip())


def network_hits() -> list[str]:
    hits = []
    for pattern in NETWORK_FILES:
        for path in GAME.rglob(pattern):
            if ".godot" in path.parts or "android" in path.parts:
                continue
            for i, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
                if NETWORK.search(line):
                    hits.append(f"{path.relative_to(ROOT)}:{i}: {line.strip()}")
    return hits


def clear_saves(folder: pathlib.Path) -> None:
    for name in SAVE_FILES:
        (folder / name).unlink(missing_ok=True)


def main() -> None:
    p = argparse.ArgumentParser(description="Mahallo testlerini çalıştırır.")
    p.add_argument("names", nargs="*", help="çalıştırılacak testler (örn. toys night); boşsa hepsi")
    p.add_argument("--godot", help="Godot 4 çalıştırılabilir dosyasının yolu")
    p.add_argument("--shots", help="ekran görüntülerinin yazılacağı klasör (pencereli çalışır)")
    p.add_argument("--resolution", default="1920x1080", help="--shots ile pencere boyutu")
    p.add_argument("-v", "--verbose", action="store_true", help="testlerin bütün çıktısını göster")
    a = p.parse_args()
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    tests = sorted(TESTS.glob("test_*.gd"))
    if a.names:
        wanted = {n.removeprefix("test_").removesuffix(".gd") for n in a.names}
        unknown = wanted - {t.stem.removeprefix("test_") for t in tests}
        if unknown:
            sys.exit("Böyle bir test yok: " + ", ".join(sorted(unknown)))
        tests = [t for t in tests if t.stem.removeprefix("test_") in wanted]

    failed = []
    hits = network_hits()
    print(("ok    " if not hits else "FAIL  ") + "rules: game/ içinde ağ kodu yok")
    if hits:
        failed.append("rules")
        print("\n".join("      " + h for h in hits))

    exe = find_godot(a.godot)
    saves = user_dir(exe)
    shots = None
    if a.shots:
        shots = pathlib.Path(a.shots).resolve()
        shots.mkdir(parents=True, exist_ok=True)
        if OVERRIDE.exists():
            sys.exit(f"{OVERRIDE} zaten var; silip yeniden deneyin.")
    backup = pathlib.Path(tempfile.mkdtemp(prefix="mahallo-save-"))
    for name in SAVE_FILES:
        if (saves / name).exists():
            shutil.move(saves / name, backup / name)
    try:
        # Yeni eklenen dosyaları Godot tanısın.
        godot(exe, ["--headless", "--import"], 600)
        if shots:
            OVERRIDE.write_text(OFFSCREEN, encoding="utf-8")
        for test in tests:
            clear_saves(saves)
            name = test.stem.removeprefix("test_")
            args = ["--resolution", a.resolution] if shots else ["--headless"]
            args += ["--script", str(test)]
            if shots:
                args += ["--", str(shots)]
            start = time.time()
            code, out = godot(exe, args, TIMEOUT)
            lines = [line.rstrip() for line in out.splitlines()]
            checks = [line for line in lines if line.startswith(("ok   ", "FAIL "))]
            bad = [line for line in lines if line.startswith("FAIL ")]
            errors = [line for line in lines if "SCRIPT ERROR" in line or line.startswith("ERROR:")]
            ok = code == 0 and not bad and not errors and "fails: 0" in lines and checks
            status = "zaman aşımı" if code is None else f"{len(checks) - len(bad)}/{len(checks)} denetim"
            print(f"{'ok    ' if ok else 'FAIL  '}{name}: {status}, {time.time() - start:.0f} sn")
            if not ok:
                failed.append(name)
            if a.verbose or not ok:
                shown = lines if a.verbose or not (bad or errors) else bad + errors
                print("\n".join("      " + line for line in shown if line))
    finally:
        OVERRIDE.unlink(missing_ok=True)
        clear_saves(saves)
        for name in SAVE_FILES:
            if (backup / name).exists():
                shutil.move(backup / name, saves / name)
        shutil.rmtree(backup, ignore_errors=True)

    print()
    if failed:
        print("Başarısız: " + ", ".join(failed))
        sys.exit(1)
    print(f"Hepsi geçti ({len(tests)} test + kural taraması).")
    if shots:
        print(f"Ekran görüntüleri: {shots}")


if __name__ == "__main__":
    main()

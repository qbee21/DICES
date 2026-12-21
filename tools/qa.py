"""Run DICES suites locally. Keep full logs out of the model context."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / ".tools" / "qa"
ENGINE = ROOT / ".tools" / "Godot_v4.8-stable_win64_console.exe"
BAD = re.compile(r"(?i)\b(?:error:|warning:|fail\b|broken )")
SUMMARY = re.compile(r"(\d+) (?:checks, |passed[, /]+)(\d+) (?:failures|failed)\s*$")
FORMAT = re.compile(r"%(?:%|[-+0-9.]*[sdif])")


def text_checks():
    """Catch missing translations, duplicate keys and broken format strings."""
    names = set()
    errors = []

    def unique(pairs):
        obj = {}
        for key, value in pairs:
            if key in obj:
                errors.append(f"duplicate key {key}")
            obj[key] = value
        return obj

    def check(key, pair):
        if not isinstance(pair, list) or len(pair) != 2 or not all(
                isinstance(s, str) and s.strip() for s in pair):
            errors.append(f"{key} missing RU/EN")
        elif FORMAT.findall(pair[0]) != FORMAT.findall(pair[1]):
            errors.append(f"{key} format mismatch")

    for path in sorted((ROOT / "localization").glob("*.json")):
        data = json.loads(path.read_text(encoding="utf-8-sig"), object_pairs_hook=unique)
        for key, pair in data.items():
            if key in names:
                errors.append(f"{path.name} duplicate {key}")
            names.add(key)
            check(key, pair)
    items = json.loads((ROOT / "resources/items.json").read_text(encoding="utf-8-sig"),
                       object_pairs_hook=unique)
    for name, row in items.items():
        for field in ("name", "desc", "example"):
            if field != "example" or field in row:
                check(name + "." + field, row.get(field))
    if not items or not names:
        errors.append("empty data")
    return len(names), len(items), errors


def evaluate(name, code, output):
    lines = [line.strip() for line in output.splitlines() if line.strip()]
    errors = [line for line in lines if BAD.search(line)]
    if code:
        errors.insert(0, f"exit {code}")
    last = lines[-1] if lines else ""
    if name == "interface":
        if "UI completed; failures: 0" not in lines:
            errors.append("UI run incomplete or failed")
        return 0, errors
    if name == "smoke":
        if last not in {"round", "reward", "lost", "push", "victory"}:
            errors.append("smoke did not finish")
        return 0, errors
    match = (re.fullmatch(r"Input checks (\d+) failures (\d+)", last)
             if name == "input" else SUMMARY.search(last))
    if not match or int(match[2]) or not int(match[1]):
        errors.append("missing or failed result: " + last)
        return 0, errors
    return int(match[1]), errors


def run(engine, name, folder):
    visual = name.startswith(("screens", "room_ui")) or name in {"interface", "input", "die_art"}
    args = ["--resolution", "1280x720", "--max-fps", "95"] if visual else ["--headless"]
    # The cinematic roster plays 14 complete strikes, including the 0.24
    # wind-up. Keep the 1850-frame watchdog but give it 30s of game time.
    if name == "screens_combat20":
        args += ["--fixed-fps", "60"]
    args += ["-s", f"tests/{name}.gd", "--quit-after", "1850" if visual else "7",
             "--", "--qa", "--sizes"]
    log = folder / (name + ".log")
    with log.open("wb") as stream:
        try:
            code = subprocess.run([engine, *args], cwd=ROOT, stdout=stream, stderr=subprocess.STDOUT,
                                  timeout=180, check=False).returncode
        except subprocess.TimeoutExpired:
            code = 124
    output = log.read_text(encoding="utf-8-sig", errors="replace")
    count, errors = evaluate(name, code, output)
    return {"suite": name, "exit": code, "checks": count, "errors": list(dict.fromkeys(errors))}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("suites", nargs="*", help="test names without extension, default all")
    parser.add_argument("--text-only", action="store_true")
    args = parser.parse_args()
    suites = sorted(p.stem for p in (ROOT / "tests").glob("*.gd"))
    if set(args.suites) - set(suites) or not suites or (args.text_only and args.suites):
        parser.error("check suite names and --text-only")
    keys, items, errors = text_checks()
    print(f"RU/EN: {keys} keys, {items} items. Issues: {len(errors)}")
    if errors:
        print("\n".join(errors[:8]))
    if args.text_only:
        return int(bool(errors))
    engine = os.getenv("GODOT") or (str(ENGINE) if ENGINE.exists() else shutil.which("godot"))
    if not engine:
        parser.error("set GODOT to a Godot 4.8 executable")
    folder = OUT / (time.strftime("%Y%m%d-%H%M%S") + f"-{os.getpid()}")
    folder.mkdir(parents=True)
    results = []
    failed = []
    for name in dict.fromkeys(args.suites or suites):
        result = run(engine, name, folder)
        results.append(result)
        if result["errors"]:
            failed.append(name)
            print(f"{name}: " + " | ".join(x[:160] for x in result["errors"][:2]), flush=True)
    report = {"keys": keys, "items": items, "translation_errors": errors, "results": results}
    (folder / "report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"{len(results)} suites, {sum(r['checks'] for r in results)} checks, "
          f"{len(failed)} failed. Logs: {folder.relative_to(ROOT)}")
    return int(bool(errors or failed))


if __name__ == "__main__":
    sys.exit(main())

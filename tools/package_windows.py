"""Export, smoke-test the extracted portable ZIP, then update the local build."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
TOOLS = ROOT / ".tools"
ENGINE = TOOLS / "Godot_v4.8-stable_win64_console.exe"
OUTPUT = ROOT / "build" / "Block-Rollers"
EXE = "Block-Rollers.exe"
ZIP = "Block-Rollers-Windows-x64.zip"
FILES = [
    "docs/README-RU.txt", "docs/README-EN.txt", "docs/ASSET_LICENSES.md",
    "docs/licenses/Godot-LICENSE.txt", "docs/licenses/Godot-COPYRIGHT.txt",
    "assets/block/chalk/Caveat-OFL.txt", "assets/fonts/rubik-OFL.txt",
    "assets/fonts/russoone-OFL.txt", "assets/fx/PixelFX-LICENSE.txt",
]


def package(stage):
    log = TOOLS / "export-windows.log"
    with log.open("wb") as stream:
        subprocess.run([ENGINE, "--headless", "--export-release", "Windows Desktop",
                        stage / EXE], cwd=ROOT, stdout=stream, stderr=subprocess.STDOUT,
                       check=True)
    if "ERROR:" in log.read_text(encoding="utf-8", errors="replace"):
        raise RuntimeError(f"Export errors in {log}")
    with zipfile.ZipFile(stage / ZIP, "w", zipfile.ZIP_DEFLATED, compresslevel=3) as archive:
        for path in [stage / EXE, *(ROOT / f for f in FILES)]:
            archive.write(path, path.name)

    extracted = stage / "extracted"
    with zipfile.ZipFile(stage / ZIP) as archive:
        archive.extractall(extracted)
    appdata = stage / "AppData"
    appdata.mkdir()
    smoke = TOOLS / "smoke-windows.log"
    smoke.unlink(missing_ok=True)
    subprocess.run([extracted / EXE, "--position", "-32000,-32000", "--windowed",
                    "--quit-after", "180", "--log-file", smoke],
                   cwd=extracted, env=dict(os.environ, APPDATA=str(appdata)),
                   check=True, timeout=90)
    output = smoke.read_text(encoding="utf-8", errors="replace")
    if "Godot Engine" not in output or "ERROR:" in output:
        raise RuntimeError(f"Check startup log at {smoke}")
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for path in extracted.iterdir():
        shutil.copy2(path, OUTPUT / path.name)
    (stage / ZIP).replace(OUTPUT / ZIP)
    print(OUTPUT / ZIP)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(dir=TOOLS) as temp:
        package(Path(temp))

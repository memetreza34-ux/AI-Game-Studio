import argparse
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


parser = argparse.ArgumentParser(description="Spielt eine lokale Lava-Runner-Kopie in Roblox Studio durch.")
parser.add_argument("place", type=Path)
parser.add_argument("--players", type=int, choices=(1, 2), default=1)
parser.add_argument("--bonus", action="store_true", help="Fährt im Sololauf beide Bonusspuren.")
parser.add_argument("--studio", type=Path, default=Path("/Applications/RobloxStudio.app/Contents/MacOS/RobloxStudio"))
args = parser.parse_args()
if args.bonus and args.players != 1:
    parser.error("--bonus erfordert einen Sololauf.")
source = Path(__file__).with_name("studio_playtest.luau").read_text(encoding="utf-8")

with tempfile.TemporaryDirectory(prefix="lava-runner-test-") as temporary:
    work = Path(temporary)
    place = work / "Test.rbxlx"
    script = work / "Test.luau"
    result = work / "result.log"
    logs = work / "studio.log"
    shutil.copyfile(args.place, place)
    source = source.replace("local playerCount = 1", f"local playerCount = {args.players}", 1)
    if args.bonus:
        source = source.replace("local checkBonus = false", "local checkBonus = true", 1)
    script.write_text(source, encoding="utf-8")
    command = [str(args.studio), "--task", "RunScript", "--localPlaceFile", str(place), "--runScriptFile",
               str(script), "--outputFile", str(result), "--quitAfterExecution"]
    if args.players == 1 and sys.platform == "darwin":
        command.insert(1, "--background")
    try:
        with logs.open("w", encoding="utf-8") as output:
            process = subprocess.run(command, stdout=output, stderr=subprocess.STDOUT, timeout=95, check=False)
    except (OSError, subprocess.TimeoutExpired) as error:
        parser.exit(1, f"Studio-Test abgebrochen. {error}\n")
    lines = result.read_text(encoding="utf-8", errors="replace").splitlines() if result.exists() else []
    prefix = "RUNNER_RELEASE_RESULT "
    data = next((json.loads(line[len(prefix):]) for line in reversed(lines) if line.startswith(prefix)), None)
    if process.returncode or not data or not data.get("passed"):
        errors = [line for line in lines if " -  Client - " in line or " -  Server - " in line]
        for line in errors[-8:]:
            print(line)
        parser.exit(1, f"Studio-Test ohne bestätigten Erfolg. Ergebnis {data}\n")
    print(json.dumps(data, ensure_ascii=False))

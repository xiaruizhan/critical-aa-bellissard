"""Exercise both the trusted proof replay and the public submission interface."""
import importlib.util
import json
import shutil
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

CHECK = Path(__file__).resolve().parent / "verifier" / "check.py"
spec = importlib.util.spec_from_file_location("judge", CHECK)
judge = importlib.util.module_from_spec(spec)
spec.loader.exec_module(judge)
cache = judge.CACHE


def reject(label, side, data, expected):
    with TemporaryDirectory() as tmp:
        folder = Path(tmp)
        (folder / "side.txt").write_text(side, encoding="ascii")
        path = folder / "proof.ndjson"
        if isinstance(data, bytes):
            path.write_bytes(data)
        else:
            shutil.copyfile(cache / data, path)
        p = subprocess.run([sys.executable, "-I", CHECK, folder],
                           capture_output=True, text=True, check=False)
        if p.returncode != 1:
            raise AssertionError((label, p.returncode, p.stdout, p.stderr))
        v = json.loads(p.stdout)
        if v["valid"] or v["score"] != 0 or v["milestone"] != "rejected" or expected not in v["reason"]:
            raise AssertionError((label, v))
        print("PASS rejected", label, "-", v["reason"], flush=True)


def main():
    for name in ("reference", "weaker", "assumed", "unfinished", "calibration"):
        if not (cache / (name + ".ndjson")).is_file():
            sys.exit(f"Missing {name}.ndjson. Finish the reference and fixtures exports first.")
    reject("calibration cannot earn credit", "test", b"{}", "side must")
    reject("empty proof", "no", b"", "nonempty")
    reject("finite fit", "yes", b'{"estimated_dim": 0.498}\n', "comparison")
    reject("conditional yes", "yes", "weaker.ndjson", "do not match")
    reject("excluded middle", "no", "weaker.ndjson", "do not match")
    reject("extra assumption", "yes", "assumed.ndjson", "assumedAnswer")
    reject("unfinished proof", "no", "unfinished.ndjson", "sorryAx")
    judge.replay(cache / "calibration.ndjson", "calibration")
    print("PASS kernel accepted independent proof of reduction (calibration only)")
    print("8 checks passed. No resolution of Bellissard's conjecture was submitted.")


if __name__ == "__main__":
    main()

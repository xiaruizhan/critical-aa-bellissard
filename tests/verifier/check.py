"""Judge an exported proof as data. Run inside the trusted, pinned Lake environment."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CACHE = ROOT / ".lake" / "aa"
REFERENCE = CACHE / "reference.ndjson"
MAX_BYTES = 1024**3
TIMEOUT = 900


class Rejection(Exception):
    pass


def run(command, purpose):
    result = subprocess.run(command, cwd=ROOT, stdin=subprocess.DEVNULL,
                            capture_output=True, text=True, errors="replace",
                            timeout=TIMEOUT)
    if result.returncode != 0:
        reason = (result.stderr + result.stdout).strip().splitlines()
        raise Rejection(purpose + " — " + (reason[-1][:250] if reason else "rejected"))
    return result.stdout


def replay(proof, target):
    if not REFERENCE.is_file():
        raise RuntimeError("prepare the trusted reference first")
    if not shutil.which("leanchecker") or not shutil.which("lean"):
        raise RuntimeError("run check.py inside the pinned Lake environment")
    if not proof.is_file() or proof.is_symlink() or not 0 < proof.stat().st_size <= MAX_BYTES:
        raise Rejection("expected a nonempty regular proof export of at most 1 GiB")
    with tempfile.TemporaryDirectory(prefix="aa-check-") as tmp:
        copied = Path(tmp) / "proof.ndjson"
        shutil.copyfile(proof, copied)
        output = run(["lean", "--run", HERE / "Compare.lean", REFERENCE, copied,
                      "AAAnswer." + target], "comparison")
        if output.strip() != "statement, definitions and axioms match":
            raise RuntimeError("unexpected comparator response")
        run(["leanchecker", "--silent", "--from-export", copied], "kernel")


def judge(folder):
    if not folder.is_dir() or folder.is_symlink():
        raise Rejection("expected a submission directory")
    if {p.name for p in folder.iterdir()} != {"side.txt", "proof.ndjson"}:
        raise Rejection("expected only side.txt and proof.ndjson")
    side_file = folder / "side.txt"
    if not side_file.is_file() or side_file.is_symlink() or side_file.stat().st_size > 5:
        raise Rejection("bad side file")
    side = side_file.read_bytes().strip()
    if side not in (b"yes", b"no"):
        raise Rejection("side must be yes or no")
    side = side.decode("ascii")
    replay(folder / "proof.ndjson", side)
    return side


def main():
    try:
        if len(sys.argv) != 2:
            raise RuntimeError("usage: check.py /path/to/submission")
        side = judge(Path(sys.argv[1]))
        verdict = dict(valid=True, milestone="formal_resolution", side=side, score=1)
        status = 0
    except Rejection as exc:
        verdict = dict(valid=False, milestone="rejected", reason=str(exc), score=0)
        status = 1
    except (RuntimeError, OSError, subprocess.TimeoutExpired) as exc:
        verdict = dict(valid=False, milestone="checker_error", reason=str(exc), score=None)
        status = 2
    print(json.dumps(verdict, sort_keys=True))
    return status


if __name__ == "__main__":
    sys.exit(main())

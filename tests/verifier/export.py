"""Run only on your own Lean sources inside the pinned Lake environment."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[2]
CACHE = ROOT / ".lake" / "aa"
# Same primitive roots and standard axioms as Lean 4.36's Lake.Check.
ROOTS = """Quot Quot.mk Quot.lift Quot.ind propext Classical.choice Quot.sound
Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land
Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList Char.ofNat List
eagerReduce Nat String String.mk Char optParam autoParam semiOutParam outParam""".split()


def export(src, out, names, *, compile_source=True):
    CACHE.mkdir(parents=True, exist_ok=True)
    module = Path(src).stem
    if compile_source:
        subprocess.run(["lean", "-o", CACHE / (module + ".olean"), src],
                       cwd=ROOT, check=True)
    env = os.environ.copy()
    env["LEAN_PATH"] = str(CACHE) + os.pathsep + env["LEAN_PATH"]
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=out.parent, delete=False) as f:
        try:
            subprocess.run(["leanexport", module, "--", *ROOTS,
                            *("AAAnswer." + x for x in names)], cwd=ROOT,
                           env=env, stdout=f, check=True)
            f.close()
            os.replace(f.name, out)
        finally:
            Path(f.name).unlink(missing_ok=True)
    print(f"exported {out.name} ({out.stat().st_size} bytes)", flush=True)


if __name__ == "__main__":
    args = sys.argv[1:]
    if args == ["reference"]:
        export("tests/verifier/Reference.lean", CACHE / "reference.ndjson",
               ["yes", "no", "calibration"])
    elif args == ["fixtures"]:
        export("tests/Fixtures.lean", CACHE / "calibration.ndjson", ["calibration"])
        export("tests/Fixtures.lean", CACHE / "assumed.ndjson", ["yes"],
               compile_source=False)
        export("tests/Fixtures.lean", CACHE / "unfinished.ndjson", ["no"],
               compile_source=False)
        export("tests/Weaker.lean", CACHE / "weaker.ndjson", ["yes", "no"])
    elif len(args) == 3 and args[0] == "solution" and args[1] in ("yes", "no"):
        dest = Path(args[2])
        dest.mkdir(parents=True, exist_ok=False)
        export("Solution.lean", dest / "proof.ndjson", [args[1]])
        (dest / "side.txt").write_text(args[1] + "\n", encoding="ascii")
    else:
        sys.exit("expected reference, fixtures, or solution {yes,no} NEW_DIRECTORY")

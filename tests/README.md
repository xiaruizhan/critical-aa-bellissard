# Formal verification

The checker is a proposal for review. The trusted base is Lean 4.36.0, mathlib at the revision in [the manifest](../lake-manifest.json), a clean copy of this package, and the commands below. All paths assume the repository root. Run the [preparation commands](../README.md#reproduce) in order. Keep the trusted checkout separate from any solution checkout.

## Solver

In your own working copy, write `Solution.lean`. Import `CriticalAA` and prove exactly one of the following named theorem statements. Supply a proof term for your chosen statement.

```lean
theorem AAAnswer.yes : CriticalAA.Bellissard
theorem AAAnswer.no : ¬ CriticalAA.Bellissard
```

Use one command, with a fresh output directory.

```sh
lake env python3 -I tests/verifier/export.py solution yes submission
lake env python3 -I tests/verifier/export.py solution no submission
```

The two files for verification are `side.txt` and `proof.ndjson`. Submit them with separate readable Lean sources, build instructions and a mathematical explanation. A reviewer should regenerate the export in a disposable environment and confirm the source matches the claim. Large exports can be distributed as release assets or compressed archives. Decompress the proof before checking it.

## Reviewer

From the clean verifier tree generate its reference export locally. Never accept a reference, Lake configuration, checker or compiled module from the solver. Check a static copy containing only the two answer files.

```sh
lake env python3 -I tests/verifier/export.py reference
lake env python3 -I tests/verifier/check.py /absolute/path/to/submission
```

The checker reads the claimed polarity and copies the export to a temporary file. [Compare.lean](verifier/Compare.lean) calls Lean's bundled Lake.Check functions to compare the selected theorem type and its referenced definitions against the challenge and to check the dependencies for unapproved axioms. Only `propext`, `Classical.choice` and `Quot.sound` are permitted. A separate `leanchecker` process replays the exported proof in Lean's kernel. No submitted source is evaluated by this checking path.

The last line is JSON. Exit 0 means formal resolution of the selected target, exit 1 means the submission failed a check and exit 2 indicates a setup or resource error. The local size limit is 1 GiB and the comparison and kernel stages each have a 900-second timeout. Resource failures warrant review. The wrapper is not an isolation environment. For third-party inputs use an offline disposable runner with OS-level resource limits. A formal pass requires independent review of the model, the statement and its relation to the literature.

## Calibration and negative controls

[Reference.lean](verifier/Reference.lean) contains two intentionally unproved challenge slots. Only the types of these slots are used. A proof depending on either slot fails the axiom check. [Fixtures.lean](Fixtures.lean) and [Weaker.lean](Weaker.lean) are test data. They are excluded from the core library. The calibration theorem proves the cut equivalence, using both implications in the library. It exercises the same comparison and kernel replay as either polarity. It is never an accepted side in the public interface.

The negative controls cover a calibration label submitted for credit, an empty export, a finite-size estimate, a conditional proof, excluded middle, a fresh axiom, and an unfinished proof. [test_verifier.py](test_verifier.py) checks the actual verdicts and rejection reasons. A passing test suite says nothing about which answer to the conjecture is true.

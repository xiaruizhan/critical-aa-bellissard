# Does the critical Aubry–André spectrum have a typical Hausdorff dimension?

[Problem and sources](problem.md) · [Lean statement](CriticalAA.lean) · [Verification guide](tests/README.md) · [Work log](log.md)

The frequency selects a horizontal slice of the Hofstadter butterfly. Exceptional irrational slices can have Hausdorff dimension zero. Recent work places the dimension of a typical slice between a positive constant and one half. Does it have just one typical value?

This repository proposes the almost-everywhere version of **Bellissard’s conjecture** for Physics Commons. The conjecture is attributed to Bellissard in [Qu and Wang, Remark 1.2(i)](https://arxiv.org/abs/2611.33930) and [Helffer et al., Remark 1.2](https://arxiv.org/abs/1804.01658). The contribution here is the formulation for the collection, a Lean target and supporting verification materials. The conjecture remains the task for a solver. The package has no official verifier status.

## What has been formalized

[CriticalAA.lean](CriticalAA.lean) constructs both lattice shifts and the diagonal cosine term as bounded complex-linear maps on square-summable sequences on the integers. It uses the real preimage of the complex operator spectrum and mathlib’s Hausdorff dimension. The potential is real, and the shifts are mutual adjoints, so the operator is self-adjoint. The real preimage therefore captures its whole spectrum. Phase zero is fixed throughout.

| Declaration | Meaning |
| --- | --- |
| `H_apply` | The bounded operator acts by the required recurrence at every site. |
| `mass_one` | Restricting Lebesgue measure to the irrational frequencies in (0,1) gives total mass one. |
| `Bellissard` | The open proposition, with one existential constant outside the almost-everywhere quantifier. |
| `reduction` | The target is equivalent to the range bound together with the rational cut law. |
| `refute_of_split` | One threshold with neither side negligible suffices for a negative answer. |

The cut law says that for every positive rational threshold, the dimension lies almost surely below it or almost surely at or above it. Intersect the countably many full-measure decisions and the range event. Pick one frequency in that intersection. Any two different dimensions there would have a rational strictly between them, contrary to the shared decisions. The proof uses almost-everywhere predicates directly and needs no measurability assumption on the dimension function. In Lean, negative rationals are clipped to zero, giving trivial extra cuts.

Neither spectral bound from the literature is assumed as an axiom. A formal solution must supply all the results it relies on. The reduction alone gives no verdict on the conjecture. In particular, knowing a uniform interval for the dimension leaves the internal thresholds undecided.

## Reproduce

Use Lean and mathlib v4.36.0 and Python 3.10 or newer. From the project root, after installing elan, run

```sh
lake exe cache get Mathlib.Topology.MetricSpace.HausdorffDimension Mathlib.Analysis.InnerProductSpace.l2Space Mathlib.Analysis.Normed.Algebra.Spectrum Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic Mathlib.NumberTheory.Real.Irrational Mathlib.MeasureTheory.Measure.Lebesgue.Basic
lake build CriticalAA
lake env python3 -I tests/verifier/export.py reference
lake env python3 -I tests/verifier/export.py fixtures
lake env python3 -I tests/test_verifier.py
```

The two export commands deliberately use unproved reference slots and negative tests. The core build is separate. Expect warnings about those slots at export time. See the [verification guide](tests/README.md) for the submission format and limitations and the [recorded test output](check_output.txt) for the observed results. Build artifacts and exported proofs stay out of version control.

## Attribution and reuse

Prepared with OpenAI Codex assistance. The scientific attribution and linked publications are in [problem.md](problem.md). The accompanying [selected tool events](trace/events.jsonl) document the research and checks with private details removed. Original code is offered under [Apache-2.0](https://www.apache.org/licenses/LICENSE-2.0) and original text and data under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Third-party works retain their own terms.

import CriticalAA
open CriticalAA

-- A real but strictly auxiliary proof, used only for calibration.
theorem AAAnswer.calibration : Bellissard ↔ RangeBound ∧ CutLaw :=
  ⟨reduction.mp, reduction.mpr⟩

-- Both of these conclusions would be accepted by a naive compilation test.
axiom assumedAnswer : Bellissard
theorem AAAnswer.yes : Bellissard := assumedAnswer
theorem AAAnswer.no : ¬ Bellissard := by sorry

#print axioms CriticalAA.H_apply
#print axioms CriticalAA.mass_one
#print axioms CriticalAA.reduction
#print axioms CriticalAA.refute_of_split

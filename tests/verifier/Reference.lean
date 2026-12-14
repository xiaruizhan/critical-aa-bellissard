import CriticalAA

/- Statement templates for Lake.Check. Only their types are used.
   The two open slots are deliberately unproved. This module must never
   be imported as evidence in a solution. -/
namespace AAAnswer

theorem yes : CriticalAA.Bellissard := by sorry
theorem no : ¬ CriticalAA.Bellissard := by sorry

theorem calibration :
    CriticalAA.Bellissard ↔ CriticalAA.RangeBound ∧ CriticalAA.CutLaw :=
  CriticalAA.reduction

end AAAnswer

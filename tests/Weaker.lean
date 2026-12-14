import CriticalAA
open CriticalAA

-- Neither of these is a resolution of the almost-everywhere question.
theorem AAAnswer.yes : RangeBound → CutLaw → Bellissard :=
  fun h k => reduction.mpr ⟨h,k⟩
theorem AAAnswer.no : Bellissard ∨ ¬ Bellissard := Classical.em _

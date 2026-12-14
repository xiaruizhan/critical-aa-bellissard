module

public import Mathlib.Analysis.InnerProductSpace.l2Space
public import Mathlib.Analysis.Normed.Algebra.Spectrum
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
public import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
public import Mathlib.NumberTheory.Real.Irrational
public import Mathlib.Topology.MetricSpace.HausdorffDimension

/-! The critical almost Mathieu operator on the full integer lattice.
The problem is a proposition. This file makes no claim to resolve it. -/

@[expose] public section
noncomputable section
open MeasureTheory
open scoped ENNReal lp

namespace CriticalAA

abbrev State := ℓ²(ℤ, ℂ)
abbrev Operator := State →L[ℂ] State

theorem p_pos : 0 < (2 : ℝ≥0∞).toReal := by simp

/-- Translation by an integer is a bounded linear map on ℓ². -/
def shift (k : ℤ) : Operator :=
  let S : State →ₗ[ℂ] State :=
    { toFun := fun u => ⟨fun n => u (n + k),
        memℓp_gen (((Equiv.addRight k).summable_iff).2
          ((lp.memℓp u).summable p_pos))⟩
      map_add' := by intros; rfl
      map_smul' := by intros; rfl }
  S.mkContinuous 1 (by
    intro u
    rw [one_mul, lp.norm_eq_tsum_rpow p_pos, lp.norm_eq_tsum_rpow p_pos u]
    exact le_of_eq (congrArg (fun x : ℝ => x ^ (1 / (2 : ℝ≥0∞).toReal))
      ((Equiv.addRight k).tsum_eq (fun n => ‖u n‖ ^ (2 : ℝ≥0∞).toReal))))

def potential (α : ℝ) (n : ℤ) : ℂ :=
  ((2 * Real.cos (2 * Real.pi * α * n) : ℝ) : ℂ)

private theorem potential_le (α : ℝ) (n : ℤ) : ‖potential α n‖ ≤ 2 := by
  rw [potential, Complex.norm_real, Real.norm_eq_abs, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
  exact mul_le_of_le_one_right (by norm_num) (Real.abs_cos_le_one _)

theorem mul_le (α : ℝ) (u : State) (n : ℤ) :
    ‖potential α n * u n‖ ≤ ‖((2 : ℂ) • u : State) n‖ := by
  change ‖potential α n * u n‖ ≤ ‖(2 : ℂ) * u n‖
  rw [norm_mul, norm_mul, Complex.norm_ofNat]
  exact mul_le_mul_of_nonneg_right (potential_le α n) (norm_nonneg _)

/-- The onsite term, with hopping fixed to 1 and modulation amplitude 2. -/
def diagonal (α : ℝ) : Operator :=
  let V : State →ₗ[ℂ] State :=
    { toFun := fun u => ⟨fun n => potential α n * u n,
        (lp.memℓp ((2 : ℂ) • u)).mono' (mul_le α u)⟩
      map_add' := fun u v => lp.ext (funext fun n => mul_add _ (u n) (v n))
      map_smul' := fun c u => lp.ext (funext fun n => mul_left_comm _ c (u n)) }
  V.mkContinuous 2 (by
    intro u
    calc
      ‖V u‖ ≤ ‖(2 : ℂ) • u‖ := lp.norm_mono (by norm_num) (mul_le α u)
      _ = 2 * ‖u‖ := by rw [norm_smul, Complex.norm_ofNat])

def H (α : ℝ) : Operator := shift 1 + shift (-1) + diagonal α

theorem H_apply (α : ℝ) (u : State) (n : ℤ) :
    H α u n = u (n+1) + u (n-1) + potential α n * u n := by
  rw [sub_eq_add_neg]
  rfl

/-- Real energies in the spectrum of this bounded operator over ℂ. -/
def energies (α : ℝ) : Set ℝ := {E : ℝ | (E : ℂ) ∈ spectrum ℂ (H α)}

def D (α : ℝ) : ℝ≥0∞ := dimH (energies α)

def frequencies : Measure ℝ :=
  volume.restrict {α : ℝ | α ∈ Set.Ioo (0:ℝ) 1 ∧ Irrational α}

/-- Bellissard's almost-everywhere question, including the stated range. -/
def Bellissard : Prop :=
  ∃ κ : ℝ≥0∞, 0 < κ ∧ κ ≤ 1 / 2 ∧ ∀ᵐ α ∂frequencies, D α = κ

theorem mass_one : frequencies Set.univ = 1 := by
  rw [frequencies, Measure.restrict_apply_univ]
  change volume (Set.Ioo (0:ℝ) 1 \ Set.range ((↑) : ℚ → ℝ)) = 1
  rw [measure_sdiff_null ((Set.countable_range ((↑) : ℚ → ℝ)).measure_zero volume), Real.volume_Ioo]
  simp

/-- The exact countable family of cuts needed to separate dimensions. -/
def cut (q : ℚ) : ℝ≥0∞ := (Real.toNNReal q : ℝ≥0∞)

def RangeBound : Prop := ∀ᵐ α ∂frequencies, 0 < D α ∧ D α ≤ 1 / 2

def CutLaw : Prop := ∀ q : ℚ,
  (∀ᵐ α ∂frequencies, D α < cut q) ∨ (∀ᵐ α ∂frequencies, cut q ≤ D α)

private theorem cuts_le {x y : ℝ≥0∞}
    (h : ∀ q : ℚ, y < cut q → x < cut q) : x ≤ y := by
  by_contra! hxy
  obtain ⟨q, _, hy, hx⟩ := ENNReal.lt_iff_exists_rat_btwn.mp hxy
  exact (h q hy).not_ge hx.le

/-- This reduction does not assume a proof of either input. -/
theorem reduction : Bellissard ↔ RangeBound ∧ CutLaw := by
  constructor
  · rintro ⟨κ, hp, hb, hc⟩
    refine ⟨hc.mono (fun α h => h.symm ▸ And.intro hp hb), ?_⟩
    intro q
    rcases lt_or_ge κ (cut q) with h | h
    · exact Or.inl (hc.mono fun _ he => he.trans_lt h)
    · exact Or.inr (hc.mono fun _ he => h.trans_eq he.symm)
  · rintro ⟨hbound, hlaw⟩
    have : IsProbabilityMeasure frequencies := ⟨mass_one⟩
    have common : ∀ᵐ α ∂frequencies, ∀ q : ℚ,
        D α < cut q ↔ (∀ᵐ β ∂frequencies, D β < cut q) := by
      apply ae_all_iff.mpr
      intro q
      rcases hlaw q with h | h
      · exact h.mono fun _ ha => iff_of_true ha h
      · have hn : ¬ (∀ᵐ β ∂frequencies, D β < cut q) := by
          intro hh
          obtain ⟨_, h₁, h₂⟩ := (h.and hh).exists
          exact h₂.not_ge h₁
        exact h.mono fun _ ha => iff_of_false (not_lt.mpr ha) hn
    obtain ⟨a, ⟨hp,hb⟩, ha⟩ := (Filter.Eventually.and hbound common).exists
    refine ⟨D a, hp, hb, common.mono ?_⟩
    intro b h
    exact le_antisymm (cuts_le fun q => (ha q).trans (h q).symm |>.mp)
      (cuts_le fun q => (h q).trans (ha q).symm |>.mp)

/-- A single cut with two non-null sides refutes the conjecture. -/
theorem refute_of_split (q : ℚ)
    (lo : ¬ (∀ᵐ α ∂frequencies, cut q ≤ D α))
    (hi : ¬ (∀ᵐ α ∂frequencies, D α < cut q)) : ¬ Bellissard :=
  fun h => ((reduction.mp h).2 q).elim hi lo

end CriticalAA

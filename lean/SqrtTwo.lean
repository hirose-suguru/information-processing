module
public import Mathlib.NumberTheory.Real.Irrational
import SqrtTwo.Lemma

public section

theorem sqrt_two_is_irrational : Irrational (Real.sqrt (2 : Real)) := by
  unfold Irrational
  simp only [Set.mem_range, not_exists]
  intro q hq

  have hq_nonneg : 0 <= q := by
    have hq_real_nonneg : (0 : Real) <= (q : Real) := by
      rw [hq]
      positivity
    exact_mod_cast hq_real_nonneg
  have hNumNonneg : 0 <= q.num := Rat.num_nonneg.mpr hq_nonneg
  have hNumCastReal : (q.num.natAbs : Real) = (q.num : Real) := by
    change ((q.num.natAbs : Int) : Real) = (q.num : Real)
    exact congrArg (fun z : Int => (z : Real)) (Int.natAbs_of_nonneg hNumNonneg)

  have hDen : Ne q.den 0 := Rat.den_ne_zero q
  have hRatio : (q.num.natAbs : Real) / q.den = Real.sqrt (2 : Real) := by
    calc
      (q.num.natAbs : Real) / q.den = (q.num : Real) / q.den := by rw [hNumCastReal]
      _ = (q : Real) := by exact_mod_cast Rat.num_div_den q
      _ = Real.sqrt (2 : Real) := hq
  have hEven : And (Dvd.dvd 2 q.num.natAbs) (Dvd.dvd 2 q.den) :=
    ratio_eq_sqrt_two_implies_even q.num.natAbs q.den hDen hRatio

  have hCoprime : Nat.gcd q.num.natAbs q.den = 1 := by simpa using q.reduced
  have hTwoDivGcd : Dvd.dvd 2 (Nat.gcd q.num.natAbs q.den) :=
    Nat.dvd_gcd hEven.1 hEven.2
  rw [hCoprime] at hTwoDivGcd
  norm_num at hTwoDivGcd

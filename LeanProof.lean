import Mathlib

theorem ratio_eq_sqrt_two_implies_even (n m : Int) (hm : Ne m 0)
    (h : (n : Real) / m = Real.sqrt (2 : Real)) : And (Dvd.dvd 2 n) (Dvd.dvd 2 m) := by
  have hm_real : Ne (m : Real) 0 := by exact_mod_cast hm
  have hmul : (n : Real) = Real.sqrt (2 : Real) * m := (div_eq_iff hm_real).mp h
  have hSquareReal : (n : Real) ^ 2 = 2 * (m : Real) ^ 2 := by
    calc
      (n : Real) ^ 2 = (Real.sqrt (2 : Real) * m) ^ 2 := by rw [hmul]
      _ = 2 * (m : Real) ^ 2 := by rw [mul_pow, Real.sq_sqrt (by norm_num)]

  have hSquareInt : n ^ 2 = 2 * m ^ 2 := by exact_mod_cast hSquareReal
  have hSquareNat : n.natAbs ^ 2 = 2 * m.natAbs ^ 2 := by
    have hSquareNatInt : (n.natAbs : Int) ^ 2 = 2 * (m.natAbs : Int) ^ 2 := by
      rw [Int.natCast_natAbs, sq_abs, Int.natCast_natAbs, sq_abs]
      exact hSquareInt
    exact_mod_cast hSquareNatInt

  have hTwoDivNSquare : Dvd.dvd 2 (n.natAbs ^ 2) := by
    rw [hSquareNat]
    exact Exists.intro (m.natAbs ^ 2) rfl
  have hTwoDivN : Dvd.dvd 2 n.natAbs :=
    Nat.Prime.dvd_of_dvd_pow Nat.prime_two hTwoDivNSquare
  cases hTwoDivN with
  | intro k hk =>
    have hEquation : 2 * (2 * k ^ 2) = 2 * m.natAbs ^ 2 := by
      rw [Eq.symm hSquareNat, hk]
      ring
    have hKM : 2 * k ^ 2 = m.natAbs ^ 2 := by nlinarith [hEquation]
    have hTwoDivMSquare : Dvd.dvd 2 (m.natAbs ^ 2) := by
      rw [Eq.symm hKM]
      exact Exists.intro (k ^ 2) rfl
    have hTwoDivM : Dvd.dvd 2 m.natAbs :=
      Nat.Prime.dvd_of_dvd_pow Nat.prime_two hTwoDivMSquare
    exact And.intro
      (Int.natCast_dvd.mpr (Nat.Prime.dvd_of_dvd_pow Nat.prime_two hTwoDivNSquare))
      (Int.natCast_dvd.mpr hTwoDivM)

theorem sqrt_two_is_irrational : Irrational (Real.sqrt (2 : Real)) := by
  unfold Irrational
  simp only [Set.mem_range, not_exists]
  intro q hq

  have hDen : Ne (q.den : Int) 0 := by exact_mod_cast Rat.den_ne_zero q
  have hRatio : (q.num : Real) / (q.den : Int) = Real.sqrt (2 : Real) := by
    calc
      (q.num : Real) / (q.den : Int) = (q : Real) := by exact_mod_cast Rat.num_div_den q
      _ = Real.sqrt (2 : Real) := hq
  have hEven : And (Dvd.dvd 2 q.num) (Dvd.dvd 2 (q.den : Int)) :=
    ratio_eq_sqrt_two_implies_even q.num q.den hDen hRatio
  have hEvenNat : And (Dvd.dvd 2 q.num.natAbs) (Dvd.dvd 2 q.den) :=
    And.intro
      (by
        have hAbs : Dvd.dvd (2 : Int) (q.num.natAbs : Int) := Int.dvd_natAbs.mpr hEven.1
        have hNat : Dvd.dvd (Int.natAbs (2 : Int)) q.num.natAbs := Int.dvd_natCast.mp hAbs
        simpa using hNat)
      (by
        have hNat : Dvd.dvd 2 (q.den : Int).natAbs := Int.natCast_dvd.mp hEven.2
        simpa using hNat)
  have hCoprime : Nat.gcd q.num.natAbs q.den = 1 := by simpa using q.reduced
  have hTwoDivGcd : Dvd.dvd 2 (Nat.gcd q.num.natAbs q.den) := by
    exact Nat.dvd_gcd hEvenNat.1 hEvenNat.2
  rw [hCoprime] at hTwoDivGcd
  norm_num at hTwoDivGcd

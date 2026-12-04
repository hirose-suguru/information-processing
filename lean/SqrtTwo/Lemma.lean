module
public import Mathlib

public section

theorem ratio_eq_sqrt_two_implies_even (n m : Nat) (hm : Ne m 0)
    (h : (n : Real) / m = Real.sqrt (2 : Real)) : And (Dvd.dvd 2 n) (Dvd.dvd 2 m) := by
  have hm_real : Ne (m : Real) 0 := by exact_mod_cast hm
  have hSquareReal : (n : Real) ^ 2 = 2 * (m : Real) ^ 2 := by
    have hRatioSquare : ((n : Real) / m) ^ 2 = 2 := by
      rw [h, Real.sq_sqrt (by norm_num)]
    field_simp [hm_real] at hRatioSquare
    simpa [mul_comm] using hRatioSquare
  have hSquare : n ^ 2 = 2 * m ^ 2 := by exact_mod_cast hSquareReal

  have hTwoDivNSquare : Dvd.dvd 2 (n ^ 2) := by
    rw [hSquare]
    exact Exists.intro (m ^ 2) rfl
  have hTwoDivN : Dvd.dvd 2 n := Nat.Prime.dvd_of_dvd_pow Nat.prime_two hTwoDivNSquare
  cases hTwoDivN with
  | intro k hk =>
    have hEquation : 2 * (2 * k ^ 2) = 2 * m ^ 2 := by
      rw [Eq.symm hSquare, hk]
      ring
    have hKM : 2 * k ^ 2 = m ^ 2 := by nlinarith [hEquation]
    have hTwoDivMSquare : Dvd.dvd 2 (m ^ 2) := by
      rw [Eq.symm hKM]
      exact Exists.intro (k ^ 2) rfl
    have hTwoDivM : Dvd.dvd 2 m := Nat.Prime.dvd_of_dvd_pow Nat.prime_two hTwoDivMSquare
    exact And.intro (Nat.Prime.dvd_of_dvd_pow Nat.prime_two hTwoDivNSquare) hTwoDivM

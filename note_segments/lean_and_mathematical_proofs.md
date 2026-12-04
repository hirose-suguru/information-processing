# コラム：数学をプログラムとして書く世界 ― Lean 4 と定理証明

最近、数学の証明をAIが行っているというニュースを見かけた方がいるかもしれません。実際に、2026年11月には、AIの支援を受けてリーマン予想の証明をLean 4の形式で発表したというニュースが大きく報じられました。他にも、AIが数学の問題に取り組み、証明を見つけた事例が話題になっています。

そして、AIによる数学の証明の盛り上がりとともに注目されているのが **Lean 4** です。Lean 4は数学の命題や証明を記述し、機械で検査できる定理証明支援系であり、プログラミング言語でもあります。Lean 4のような言語を用いて、数学の命題と証明を機械が検査できる形で記述したものを **形式証明** といいます。

## 1. 数学の主張をコードで証明する

Leanで普通の関数を書く例から始めます。

```lean
def double (n : Nat) : Nat := n * 2
```

`Nat` は自然数の型です。`n : Nat` は「入力 `n` は自然数」、最後の `: Nat` は「この関数は自然数を返す」という指定です。プログラムで入力と出力の種類を記す書き方です。

Lean の環境には、自然数や足し算などの定義に加えて、Mathlib には証明済みの数学の定理がたくさん収録されています。たとえば `Nat.add_comm` は「どんな自然数 `a` と `b` でも、`a + b = b + a`」という交換法則です。既にある定理を、問題で与えられた条件と組み合わせて新しい結論を証明できます。

```lean
import Mathlib

theorem swap_addends (a b c : Nat) (sum_eq_c : a + b = c) : b + a = c := by
  rw [Nat.add_comm b a]
  exact sum_eq_c
```

`swap_addends` は「足し算の順序を入れ替える」という定理の名前です。`sum_eq_c` は与えた条件 `a + b = c` の名前です。

`rw` は、既知の等式を使って目標を書き換える指示です。`Nat.add_comm b a` は左辺 `b + a` をLeanが探し、`a + b` に置き換えます。

```text
書き換え前：b + a = c
書き換え後：a + b = c
```

そして、 `exact` というのが`because` みたいな意味で、今回は 「`sum_eq_c : a + b = c` より題意は示された」みたいな感じです。LEANには単独で`Q.E.D` とか「証明終」みたいなマークはありません。なぜならプログラムとして成立した時点で証明が完了するからです。つまり、Lean側が自動で「`because a + b = c`ね、おっけい証明完了や！！」ってやってくれるということです。

命題を証明の型として扱い、証明をその型に合うものとして扱う対応関係を **カリー＝ハワード対応** と呼びます。関数の出力の型に値を合わせるように、証明では示したい命題に証明を合わせます。

証明が少し長くなると、Lean のエディターには「今どの主張を示す必要があるか」と「すでに使える前提」が表示されます。前提を使って目標を満たす証明を組み立てる様子は、関数が入力を受け取って出力を作る流れとつながっています。

## 2. 自然数の和の公式を証明する

では、例題として自然数の和の公式を定理として証明してみましょう。証明するのは

**定理**：$1 + 2 + \cdots + n = \frac{n(n+1)}{2}$。
です。

### 合計を返す関数を定義する

まず、自然数 `n` を受け取り、1 から `n` までの合計を返す関数 `N_sum` を定義します。

```lean
import Mathlib

def N_sum (n : Nat) : Nat :=
  match n with
  | 0 => 0
  | k + 1 => (k + 1) + N_sum k
```

`(n : Nat)` で引数 `n` を宣言し、`match n with` でその値を場合分けしています。
`| a => b` は `if n == a then N_sum = b` みたいな感じです。入力が `0` なら合計は `0`、入力が `k + 1` なら、その数 `k + 1` に `N_sum k` の結果を足します。たとえば `N_sum 3` は `3 + N_sum 2`、さらに `3 + 2 + N_sum 1` と展開され、最終的に `3 + 2 + 1 + 0` になります。

### 定義した関数の性質を証明する

では実際に証明してみましょう。

```lean
theorem N_sum_formula (n : Nat) :
    (N_sum n : ℚ) = (n : ℚ) * ((n : ℚ) + 1) / 2 := by
  induction n with
  | zero =>
      simp [N_sum]
  | succ n ih =>
      simp only [N_sum, Nat.cast_add, Nat.cast_one]
      rw [ih]
      ring
```

右辺の式自体は分数が入るので有理数を表す型の `Q` を使っています。

関数の入力の場合分けは`match A with`でしたが、定理の証明では `induction A with` を使います。

ここから少し難しいのですが、`Nat` の値は `zero`（0）か `succ n`（`n` の次の数）で作られます。そして、この場合分けは、`zero` が `n.zero` みたいなもので、`suuc n` が `n.succ(n)` みたいなものです。

- `zero`：`n = 0` の場合。`simp [N_sum]` は `simp` がその右にある関数だとかそういうのを使って良い感じに計算してーって意味です。先ほども言いましたが「使ってー」さえ言えばLeanが上手くやってくれます。
- `succ n`：`n` で成り立つと仮定して、`n + 1` でも成り立つことを示す場合。`ih` は帰納法の仮定(`induction hypothesis`)で、この場合は`(N_sum n : ℚ) = (n : ℚ) * ((n : ℚ) + 1) / 2` です。

`simp only [N_sum, Nat.cast_add, Nat.cast_one]` は関数の再帰定義を展開し、自然数から有理数への変換を式に反映します。`succ n` の場合、目標は概ね次の形になります。

```text
(n + 1) + N_sum n = (n + 1) * (n + 2) / 2
```

`rw [ih]` は、目標にある `N_sum n` を帰納法の仮定 `ih` の右辺 `n * (n + 1) / 2` に置き換えます。すると、証明する式は次の形です。

```text
(n + 1) + n * (n + 1) / 2 = (n + 1) * (n + 2) / 2
```

`ring` は、分配法則などで両辺を展開・整理し、同じ式になることを確かめるタクティクです。この等式は両辺とも `((n + 1) * (n + 2)) / 2` に整理されます。Lean のカーネルは、`ring` が作った証明を検査します。

この例では、プログラムの再帰定義と数学的帰納法が対応しています。再帰関数の「0 の場合」と「次の数の場合」が、証明の「基底ケース」と「帰納ステップ」にそのまま現れます。

## 3. 背理法もコードとして書ける

背理法で「√2 は無理数である」と示す証明を考えます。みなさんも1度はこの証明をやったことがあると思います。さらっと説明すると、
- 有理数は互いに素な整数 `m`, `n`（`n ≠ 0`）を使って `m / n` と表せる
- √2 が有理数だと仮定したときに`m`, `n` が どちらも2の倍数になる
- `m`, `n` が互いに素という仮定に反するため矛盾し、√2は無理数であることが示される

という流れです。


まず、整数`n`, `m`（`m`は0でない）について、`n / m = √2`なら`n`と`m`がともに2の倍数になる補題を証明します。その後、この補題を使って√2が無理数であることを示します。

```lean
-- lean/SqrtTwo/Lemma.lean
theorem ratio_eq_sqrt_two_implies_even (n m : Nat) (hm : Ne m 0)
    (h : (n : Real) / m = Real.sqrt (2 : Real)) : And (Dvd.dvd 2 n) (Dvd.dvd 2 m) := by
  have hm_real : Ne (m : Real) 0 := by exact_mod_cast hm
  have hSquareReal : (n : Real) ^ 2 = 2 * (m : Real) ^ 2 := by
    have hRatioSquare : ((n : Real) / m) ^ 2 = 2 := by
      rw [h, Real.sq_sqrt (by norm_num)]
    field_simp [hm_real] at hRatioSquare
    simpa [mul_comm] usng hRatioSquare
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
```
まず、この補題の `And (Dvd.dvd 2 n) (Dvd.dvd 2 m)` は `And` が「かつ」で、`Dvd.dvd a b` が `b` を `a` で割り切れる、という意味です。つまり、`m`, `n` がともに2の倍数であるということを言っています。

`have a: b` は `name the fact b as a` みたいな感じです。
`have hm_real : Ne (m : Real) 0 := by exact_mod_cast hm` は 「仮定の「整数 `m` は 0でない」を用いて良い感じにやると実数全体に拡張した `m` も 0でない」ということを言っています。人間にとっては自明ですが、Leanでは整数と実数は別の型なのでわざわざこのようにして証明しています。
`rw [h, Real.sq_sqrt (by norm_num)]` は `((n : Real) / m) ^ 2 = 2` を `h: (n : Real) / m = Real.sqrt (2 : Real))` と `Real.sq_sqrt` で良い感じに書き換えるということです。
まず `h` より `Real.sqrt (2 :Real) ^ 2 = 2` となり、その後 `Real.sq_sqrt` という「`Real.sqrt x` を 2乗すると `x` になる」という自明すぎる定理を使って `2=2` となることで、
`((n : Real) / m) ^ 2 = 2` が示されました。
次の `field_simp` の文は `hRealSquare ((n : Real) / m) ^ 2 = 2)` を `hm_real (Ne (m: Real) 0)` を使って綺麗にしましょうっていうことです。
`simpa [mul_comm] using hRatioSquare` は `mul_comm`(掛け算の交換法則) で `hRatioSquare` を整理するという意味です。

```lean
-- lean/SqrtTwo.lean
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
```

`ratio_eq_sqrt_two_implies_even`の結論`And (Dvd.dvd 2 n) (Dvd.dvd 2 m)`は、「2が`n`を割り切り、かつ2が`m`を割り切る」という意味です。`Dvd.dvd a b`は`b`が`a`で割り切れること、`And P Q`は命題`P`と`Q`の両方を表します。

`have h : P := ...`は、命題`P`を証明し、その証明に`h`という名前を付けます。たとえば、`hm_real`は自然数`m`が0でないという仮定`hm`を実数に移した事実です。分数を二乗した式から分母を払うときに使います。`exact_mod_cast`は、自然数上の仮定を実数上の事実に型変換しています。

最後の`sqrt_two_is_irrational`が「√2は無理数」という命題そのものです。Mathlibの`Irrational`は有理数`q`を使って定義されるため、ここでは`q`の分子・分母を補題に渡しています。`q.reduced`により、その分子の絶対値と分母は互いに素です。一方、補題から両方が2で割り切れるので、互いに素という条件に矛盾します。

補題は`lean/SqrtTwo/Lemma.lean`、本題は`lean/SqrtTwo.lean`に分け、本題から補題を`import`しています。プロジェクト直下で`lake build SqrtTwo`を実行すると両方をコンパイルできます。

## 4. 機械が確かめるもの

Lean が確認する対象は、形式化された命題と、その命題に対して書かれた証明です。自然言語の文章を Lean で扱うには、文章の内容を命題や定義に形式化します。

たとえば、定理の条件を形式化するときに人間が間違えれば、Lean が確認する対象も意図とずれてしまいます。また、数学ライブラリや公理を使った場合は、それらを含む前提の上で証明が成り立つことを確認します。Lean の強みは、形式化された範囲で推論の抜けや誤りを機械的に検出できる点です。

巨大な証明も小さなカーネルで検査できます。証明を作る手順（タクティク）が証明項を組み立て、カーネルがその証明項を確認するため、検査の中心を小さく保てます。

## 5. AI の数学証明を Lean で確かめる

2026年11月、Anthropic に在籍する数学者 Levent Alpöge が、自社のAIであるClaudeと取り組み、リーマン予想の証明を見つけたと発表し、Lean 4で書かれた証明を公開しました。LeanとMathlibのコミュニティは、公開された証明と、証明対象の命題がリーマン予想を正しく表しているかを検査したと発表しています。大規模な形式証明を機械が検査できることが、ニュースの大きなポイントです。

この仕組みでは、形式証明の検査と、命題や定義が人間の意図した数学的主張を正確に表しているかの確認を行います。Lean は前者を機械的に検査し、数学者は後者も含めて証明の内容を読み解きます。

同じくLeanを使った例として、Google DeepMindのAlphaProofはIMO 2024の問題に取り組みました。問題をLeanの形式言語に翻訳したうえで、システムが証明を探索しました。自然言語の問題を形式化する作業と、形式化された問題の証明を探す作業は、別々の難しさを持っています。

Lean は AI が出した形式証明を、形式化された命題について検査します。形式証明を成果物にすることで、AIの説明を機械が確認できる推論につなげます。形式化する手間はかかりますが、数学とプログラミング、そしてAIが交わる面白い領域です。

## 6. ブラウザーで動かしてみる

Lean 4 は Web エディターでも試せます。たとえば [Lean 4 Web Editor](https://live.lean-lang.org/) を開き、次の短い定理を入力してみましょう。

```lean
theorem add_zero_example (n : Nat) : n + 0 = n := by
  rfl
```

`n : Nat` は、`n` が自然数であることを示します。`n + 0 = n` は Lean の自然数の加法の定義から計算できるため、`rfl` で証明できます。`n + 1 = n` のように成り立たない式に変えると、Lean は目標を証明できず、どこが一致しないかを表示します。

次に `and_left` の証明で `exact hp` を別の名前に変えたり、`intro` の行を一つずつ外したりして、前提と目標がどう変わるかを観察してみてください。Lean は、プログラムを書くことと数学を証明することの共通点を、実際に手を動かしながら体験できる言語です。

## 参考

- [Theorem Proving in Lean 4 ― Propositions and Proofs](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/)
- [Lean community ― Lean verification of the Riemann Hypothesis](https://leanprover-community.github.io/blog/posts/riemann-hypothesis/)
- [Google DeepMind ― AI achieves silver-medal standard solving International Mathematical Olympiad problems](https://deepmind.google/blog/ai-solves-imo-problems-at-silver-medal-level/)

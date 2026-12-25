# Computational Number Theory and Algebra with Sidef

A research-oriented guide to exact arithmetic, computational number theory, algebraic structures, and analytic methods in Sidef.

> **Documentation baseline:** Sidef 26.12 (December 2026). API names and semantics in this guide are checked against the Sidef POD documentation for that release. A newer development checkout may contain additional changes; consult the installed POD when behavior differs.
>
> **Audience:** readers who have already completed `SIDEF_BEGINNER_GUIDE.md` and are comfortable with standard mathematical notation, elementary number theory, and basic programming. The focus here is on mathematical ideas that affect an implementation, the correct Sidef abstraction, and the limits of what a computation proves.

Sidef is especially useful when a problem can be expressed in terms of exact integers, rationals, modular rings, multiplicative functions, recurrences, polynomials, or low-degree algebraic extensions. Its `Number` type provides arbitrary-precision arithmetic and a large number-theoretic API. Dedicated classes such as `Mod`, `Polynomial`, `PolynomialMod`, `Gauss`, and `Quadratic` make several algebraic structures explicit rather than simulating them with ordinary integers.

## Contents

1. [Working conventions and the mathematical data model](#1-working-conventions-and-the-mathematical-data-model)
2. [Exact arithmetic, conversion, precision, and representation](#2-exact-arithmetic-conversion-precision-and-representation)
3. [Integer arithmetic, roots, logarithms, digits, and bit operations](#3-integer-arithmetic-roots-logarithms-digits-and-bit-operations)
4. [Computational patterns: ranges, iteration, sequences, and search](#4-computational-patterns-ranges-iteration-sequences-and-search)
5. [Factorization and prime structure](#5-factorization-and-prime-structure)
6. [Primality, prime generation, and prime counting](#6-primality-prime-generation-and-prime-counting)
7. [Divisors and multiplicative arithmetic functions](#7-divisors-and-multiplicative-arithmetic-functions)
8. [Dirichlet convolution, inversion, and summatory functions](#8-dirichlet-convolution-inversion-and-summatory-functions)
9. [Modular arithmetic and congruence problems](#9-modular-arithmetic-and-congruence-problems)
10. [Quadratic residues, symbols, and local methods](#10-quadratic-residues-symbols-and-local-methods)
11. [Recurrences, Lucas sequences, and special integer sequences](#11-recurrences-lucas-sequences-and-special-integer-sequences)
12. [Continued fractions and Diophantine equations](#12-continued-fractions-and-diophantine-equations)
13. [Polynomial algebra](#13-polynomial-algebra)
14. [Algebraic number theory with `Gauss` and `Quadratic`](#14-algebraic-number-theory-with-gauss-and-quadratic)
15. [Quaternions and norm identities](#15-quaternions-and-norm-identities)
16. [Analytic number theory and special functions](#16-analytic-number-theory-and-special-functions)
17. [Combinatorics, partitions, and discrete structures](#17-combinatorics-partitions-and-discrete-structures)
18. [Randomness, experiments, and performance](#18-randomness-experiments-and-performance)
19. [Common pitfalls and verification strategy](#19-common-pitfalls-and-verification-strategy)
20. [Mathematical API index](#20-mathematical-api-index)
21. [Further documentation and references](#21-further-documentation-and-references)

---

## 1. Working conventions and the mathematical data model

### 1.1 Calls as functions or methods

Most number-theoretic operations are available in both functional and method form:

```ruby
say euler_phi(360)
say 360.euler_phi

say factor(360)
say 360.factor

say primepi(1000)
say 1000.primepi
```

The functional form is often clearer when an operation has several arguments; method syntax is convenient for chains. In Sidef 26.12, `say`, `print`, and `return` accept a full expression according to standard operator precedence (for example, `say 1 + 2` prints `3`, and `say (4).sqrt` evaluates `(4).sqrt` before printing), and prefix unary `^` binds more tightly than method calls so `^(10).map{.sqr}` is parsed as `(^10).map{.sqr}`.

### 1.2 Mathematical objects are not interchangeable

Choose the object that matches the mathematical structure:

| Mathematical setting | Sidef representation | Typical use |
|---|---|---|
| Integers, exact rationals, real approximations, complex values | `Number` | arithmetic functions, estimates, exact rational identities |
| Residue ring $\mathbb{Z}/m\mathbb{Z}$ | `Mod(a,m)` | modular powers, inverses, recurrences |
| Univariate polynomial ring | `Polynomial` | polynomial identities, gcds, derivatives, roots |
| Polynomial quotient $R[x]/(f)$; or $\mathbb{F}_p[x]$ with scalar prime modulus | `PolynomialMod(poly,f)`; `PolynomialMod(poly,p)` | polynomial residue classes, finite-field polynomial arithmetic and factorization |
| Gaussian integers | `Gauss(a,b)` | arithmetic in $\mathbb{Z}[i]$, Gaussian factorization |
| Quadratic ring model | `Quadratic(a,b,p,q)` | elements $a+bt$ with $t^2=p+qt$ |
| Quaternions | `Quaternion(a,b,c,d)` | noncommutative products and four-square norm identities |
| Complex values | `Complex(a,b)` or `a+b*i` | analytic functions and complex evaluation |
| Exact numerator/denominator object | `Fraction(a,b)` | rational functions and expressions not reduced automatically |

A useful rule is to avoid encoding a quotient ring with ordinary integers and repeated `%` operations when `Mod` or `PolynomialMod` can express the intended structure directly. Doing so reduces accidental mixing of moduli and makes inverses and reductions explicit.

### 1.3 Notation

The guide uses standard arithmetic-function notation:

- $\varphi(n)$ — Euler totient; $\lambda(n)$ — Carmichael function.
- $\tau(n)=\sigma_0(n)$ — number of positive divisors; $\sigma_k(n)=\sum_{d\mid n} d^k$.
- $\mu(n)$ — Möbius function; $M(x)=\sum_{n\le x} \mu(n)$.
- $\omega(n)$ — number of distinct prime factors; $\Omega(n)$ — number counted with multiplicity.
- $\mathrm{rad}(n) = \prod_{p\mid n}p$
- $v_p(n)$ — $p$-adic valuation.
- $\Lambda(n)$ — von Mangoldt function; $\psi(x)=\sum_{n\le x}\Lambda(n)$ in analytic number theory. Sidef also has a *Dedekind psi arithmetic function* commonly written $\psi(n)$ (`psi(n)`); keep the two uses distinct in your notes.

`tau(n)` as a number-theoretic function is the divisor-count function. `Num.tau` is a mathematical constant ($2\pi$); do not confuse the method/function with the constant.

---

## 2. Exact arithmetic, conversion, precision, and representation

### 2.1 Integers and exact rationals

Sidef integers are arbitrary precision. Rational arithmetic is exact when operands are exact:

```ruby
var a = 1/3 + 1/6
say a                 # 1/2
say as_frac(a)        # "1/2"

var b = 355/113
say as_frac(b)
say (b - Num.pi)      # floating-point comparison with π
```

Use exact rational values for identities, polynomial coefficients, continued fractions, and combinatorial formulae. Introduce floating-point values only when approximation is intended.

An integer division operator and ordinary division have different mathematical meanings:

```ruby
say (17 / 5)          # exact rational 17/5
say (17 // 5)         # integer quotient (floor division)
say (17 % 5)          # remainder
```

For negative operands, remember that floor division is not truncation toward zero. When the desired rounding convention matters, use the explicit helpers in Section 3.

### 2.2 Rational values and `Fraction`

Ordinary rational `Number` arithmetic is generally the natural choice for reduced exact fractions. `Fraction` is a separate numerator/denominator object, useful when the numerator and denominator may themselves be symbolic objects such as polynomials.

```ruby
var f = Fraction(Polynomial([1, 0, -1]), Polynomial([1, -1]))
say f
say f.nu                 # numerator
say f.de                 # denominator
say f.reduce             # simplify / reduce when supported
```

The `Fraction` class stores its two parts as supplied; do not assume every construction is automatically normalized to relatively prime numerator and denominator. Relevant accessors include `nu`/`numerator`, `de`/`denominator`, `nude`, and `parts`; conversion and presentation methods include `to_n`, `lift`, `as_mixed`, `to_s`, and `pretty`. It also provides arithmetic, inversion, powers, modular operations, and predicates such as `is_zero`, `is_one`, `is_proper`, and `is_improper`. See the `Fraction` POD for exact coercion and reduction semantics.

### 2.3 Floating-point precision

Sidef uses MPFR-backed arbitrary-precision floating-point arithmetic. Precision is measured in **bits**, not decimal digits:

```ruby
local Num!PREC = 512
say sqrt(2)
say Num.pi
```

The default precision is 192 bits (roughly 57 decimal significant digits). A scoped `local` setting is preferable to changing the global value permanently: it also applies to callees during that dynamic scope and is restored afterward.

`Num!ROUND` controls MPFR rounding:

| Value | Mode |
|---:|---|
| `0` | nearest (ties to even) |
| `1` | toward zero |
| `2` | toward positive infinity |
| `3` | toward negative infinity |
| `4` | away from zero (where supported by the MPFR version) |
| `5` | faithful rounding (where supported) |

Increasing precision does not turn a floating-point result into a proof. For a primality or divisibility claim, use exact integer methods. For root isolation or comparing close approximations, increase precision and use exact bounds or interval reasoning where the problem requires certification.

### 2.4 Complex values

Construct complex values explicitly when that clarifies the calculation:

```ruby
var z = Complex(3, 4)
say z.abs             # 5
say z.arg
say z.conj
say (3 + 4i)
```

The `Complex` type supports complex arithmetic and standard analytic functions. `Number` also provides related methods for real and imaginary parts, conjugation, arguments, roots of unity, and complex powers. Exact integer/rational inputs can be retained as long as possible; transcendental functions normally produce approximate values.

### 2.5 Number conversion and display

Useful conversions and representations include:

```ruby
var n = Number("101101", 2)
say n                  # 45
say n.as_bin           # "101101"
say n.as_hex           # "2d"
say n.base(36)
say Number("2d", 16)

say (355/113).as_frac
say (1/7).as_dec(30)    # decimal expansion to the requested places
say 123456789.commify
```

Common conversions include `to_s`, `to_n`, `to_f`, `as_int`, `as_rat`, `as_frac`, `as_bin`, `as_oct`, `as_hex`, `as_dec`, and `base`. Use `to_f` deliberately: it discards exactness. `to_poly` lifts a scalar into a constant polynomial.

`digits(base)` returns digits least-significant first; `bits` presents the binary digits most-significant first. In Sidef 26.12, `digits(n, base)` uses a generalized subquadratic algorithm for arbitrarily large bases `b` (removing the previous quadratic fallback). `digit(k)` is indexed from the right for nonnegative $k$, while negative indices count from the left. `digits2num`/`from_digits` reconstruct a number from a digit array.

```ruby
say 1234.digits           # [4, 3, 2, 1]
say 1234.digits(16)
say 1234.digit(0)         # 4
say 1234.digits_sum
say digital_root(1234)
say 1234.flip             # reverse decimal digits
say 1234.len(2)           # binary length
```

`egypt_greedy(q)` performs the greedy unit-fraction (Fibonacci–Sylvester) decomposition of a positive rational input. It is an exact decomposition routine, but the resulting denominators can grow very rapidly.

### 2.6 Constants and naming collisions

Mathematical constants are available through `Num`, for example `Num.pi`, `Num.e`, `Num.gamma`, `Num.CatalanG`, `Num.EulerGamma`, `Num.ln2`, and `Num.tau`. A few names are also used as functions with different meanings:

- `Num.pi` is $\pi$, while `pi(n)`/`primepi(n)` counts primes up to $n$.
- `Num.tau` is $2\pi$, while `tau(n)` counts positive divisors.
- `Num.gamma` is Euler's constant $\gamma$, while `gamma(x)` is the gamma function.

Prefer explicit qualification for constants in code where a name collision is possible.

---

## 3. Integer arithmetic, roots, logarithms, digits, and bit operations

### 3.1 Integer roots and exact powers

For integer algorithms, use integer-root methods rather than floating approximations:

```ruby
say 100.isqrt             # 10
say [100.isqrtrem]        # [10, 0]
say 1000.icbrt            # 10
say (10**80).iroot(5)
say [999.irootrem(3)]

say ipow(3, 100)          # exact integer power
say ipow2(100)
say ipow10(40)
say ilog(10**30, 10)      # exact floor logarithm
say ilog2(1024)
say ilog10(999)
```

`isqrt`, `icbrt`, and `iroot(k)` return the floor of the corresponding nonnegative integer root. Their `...rem` variants return both the root and the residual quantity, making it possible to test exact powers without recomputing a large exponent. `perfect_root` detects an integer that is an exact $k$-th power for some exponent, whereas `iroot(k)` solves a specified root problem.

For nonnegative integers, the basic invariant is

$$
r^k \le n < (r+1)^k,
$$

where `r = n.iroot(k)`. This is often the right primitive for search bounds, perfect-power tests, and pruning.

### 3.2 Floating roots and logarithms

Use `sqrt`, `cbrt`, and `root(x,k)` for approximate real roots; `log`, `ln`, `log2`, `log10`, `exp`, `exp2`, and `exp10` for transcendental evaluations. `exp(base, exponent)` is also available as a two-argument power form. `lgrt` solves the logarithm-root equation $x^x \approx n$; it is not an integer logarithm.

For exact work, use `ilog`, `ilog2`, `ilog10`, `ipow`, and `iroot` rather than applying `floor(log(...))` to a floating-point result.

### 3.3 Rounding and integer division conventions

```ruby
say floor(-2.5)           # -3
say ceil(-2.5)            # -2
say round(1234.567)       # nearest integer
say round(1234.567, 2)    # round at the hundreds place
say round(3.14159, -3)    # round to three decimal places

say idiv_ceil(7, 2)
say idiv_trunc(-7, 2)
say idiv_round(7, 2)
```

The number of decimal places in `round` follows Sidef's convention: positive $k$ rounds to the left of the decimal point, negative $k$ rounds to $|k|$ places after it. Use `idiv_ceil`, `idiv_trunc`, and `idiv_round` when an algorithm explicitly needs ceiling, truncation, or nearest-integer quotient. Do not silently substitute `//` for these operations.

### 3.4 Bitwise operations

Sidef provides bit tests and mutation-style operations on integer values:

```ruby
var n = 0b101100
say getbit(n, 2)           # 1
say setbit(n, 0).as_bin
say clearbit(n, 3).as_bin
say flipbit(n, 1).as_bin

say n.popcount
say hamdist(0b1010, 0b1100)
say n.lsb                  # least significant set-bit index
say n.msb                  # most significant bit index
say n.bit_scan0(0)
say n.bit_scan1(0)
```

The core API includes bitwise operators `&`, `|`, `^`, `~`, shifts `<<` and `>>`, `getbit`/`bit`, `setbit`, `clearbit`, `flipbit`, `bit_scan0`, `bit_scan1`, `lsb`, `msb`, `popcount`, `hamdist`, and `rotate`. `rotate(n,k,base)` rotates the digits of $n$ in the given base; the default base is 10, so specify base 2 for binary rotation.

These methods are useful for bitset algorithms, binary recurrences, and encoding, but arithmetic masks should be chosen with care for negative integers because Sidef follows integer bitwise semantics rather than a fixed-width unsigned machine representation.

---

## 4. Computational patterns: ranges, iteration, sequences, and search

### 4.1 Generating values with `of` and `by`

`n.of { ... }` evaluates a block at indices $0$ through $n-1$ and collects the results. `n.by { ... }` searches nonnegative integers and returns the first $n$ values for which the block is true.

```ruby
say 10.of { .fib }
say 10.of { |k| k*k }
say 10.by { .is_prime }
say 10.by { .is_square }
```

The leading-dot form refers to the current block argument. Explicit parameters are often preferable in nontrivial code:

```ruby
say 20.by {|n| n.is_composite && n.is_squarefree }
```

The ordinal-looking methods `st`, `nd`, `rd`, and `th` all select the requested zero-based occurrence satisfying a predicate. They are syntactic variants, not different mathematical operations.

### 4.2 Ranges and lazy sequences

Use `range(a,b,step)`, `a..b`, `downto`, `times`, and `run` to express finite iteration. In Sidef 26.12, calling `.times` without a block returns a lazy/iterable range from `0` to `n-1` (for example, `5.times.map { _ }` yields `[0, 1, 2, 3, 4]`). For a long or conceptually infinite sequence, `Math.seq` constructs a lazy sequence:

```ruby
var fibs = Math.seq(0, 1, {|a| a[-1] + a[-2]})
say fibs.first(20)

var primes = Math.seq(2, {|a| a[-1].next_prime})
say primes.first(30)
```

A lazy sequence avoids constructing all intermediate terms, but requesting a distant term may still require generating every earlier term unless the recurrence has a direct or fast-doubling method. For Fibonacci and Lucas sequences, use their dedicated methods for large indices.

### 4.3 Binary search over monotone predicates

The `bsearch` family searches integer intervals without materializing them. The comparison block should have the monotonicity required by the selected variant:

```ruby
say bsearch(20, {|k| k*k <=> 49 })
say bsearch(3, 1000, {|k| k**k <=> 3125 })

say bsearch_ge(1_000_000, {|k| k.exp <=> 1e9})
say bsearch_min(1, 1_000_000, {|k| primepi(k) <=> 100})
say bsearch_max(1, 1_000_000, {|k| primepi(k) <=> 100})
```

`bsearch_solve` is useful for numerical inversion, but a floating-point comparison can be sensitive near a root. For exact integer inversion, supply an exact monotone comparison. For example, invert the prime-counting function using exact `primepi` values rather than estimating with `li(x)`.

### 4.4 Summation, products, means, and memoization

Use `sum` and `prod` when a finite expression is naturally a reduction:

```ruby
func harmonic(n) {
    sum(1..n, {|k| 1/k})
}

func superfactorial(n) {
    prod(1..n, {|k| k!})
}

say harmonic(10)
```

Sidef includes `arithmetic_mean`, `geometric_mean`, `harmonic_mean`, `median`, `variance`, and `stddev` (also available as `avg` for arithmetic mean, as Math functions and Array methods).

Recursive definitions with repeated subproblems can use the `is cached` trait:

```ruby
func a(n) is cached {
    return n if n <= 1
    a(n-1) + a(n-2)
}
```

Memoization is appropriate when repeated arguments recur. It can become a memory problem for a search that visits many distinct states; in that case, iterative dynamic programming, a bounded cache, or a more informative search order may be preferable.

---

## 5. Factorization and prime structure

### 5.1 Factorization interface

The primary interface is `factor` and `factor_exp`:

```ruby
say 360.factor
# [2, 2, 2, 3, 3, 5]

say 360.factor_exp
# [[2, 3], [3, 2], [5, 1]]
```

The exponent form is generally the better representation for arithmetic-function calculations. If

$$
n=\prod_{i=1}^{r}p_i^{e_i},
$$

then a multiplicative function can be evaluated from the prime-power contributions without explicitly generating divisors.

```ruby
var n = 720
say n.omega          # number of distinct prime factors
say n.bigomega       # number of prime factors with multiplicity
say n.lpf            # least prime factor
say n.gpf            # greatest prime factor
say n.rad            # radical
say n.core           # squarefree part in Sidef's convention
say n.prime_signature

for pair in (n.factor_exp) {
    var (p, e) = pair...
    say "#{p}^#{e}"
}
```

`rad(n)` and `core(n)` are not synonyms. `rad(n)` is the product of the distinct primes dividing $n$. `core(n)` is the squarefree kernel obtained by removing the largest square divisor. They coincide for squarefree $n$, but not in general.

Other useful factorization-derived methods include `factor_map`, `factor_prod`, and `factor_sum`:

```ruby
say 5040.factor_prod {|p,e| (p-1) * p**(e-1) }
# Euler phi(5040)

say 5040.factor_sum {|p,e| e }
# bigomega(5040)
```

The `factor_*` reducers are especially useful for defining multiplicative functions. `factor_map` returns the list of local contributions; `factor_prod` multiplies them and `factor_sum` adds them.

### 5.2 Valuations and prime signatures

`valuation(n,p)` computes the exponent of a prime $p$ in $n$ (and has a generalized interpretation for composite divisors). For a prime $p$, this is the usual $v_p(n)$:

```ruby
say valuation(2**32, 2)   # 32
say valuation(2**32, 4)   # 16
say 720.valuation(3)      # 2
```

The factorial valuation is available as `factorial_valuation(n,p)` and is governed by Legendre's formula:

$$
v_p(n!)=\sum_{j\ge 1}\left\lfloor\frac{n}{p^j}\right\rfloor.
$$

Use the formula rather than constructing $n!$ when the only desired quantity is its prime exponent.

`prime_signature(n)` returns the sorted list of exponents in the prime factorization. It classifies integers up to permutation of their prime factors: for example, numbers with signature `[2,1]` are products $p^2q$ with distinct primes. `prime_signature_inverse` and its length variant invert this classification under the API's specified conventions.

Related factorization invariants include:

- `sopf(n)`: sum of distinct prime factors;
- `sopfr(n)`: sum of prime factors counted with multiplicity;
- `gpf_sum` and `lpf_sum`: summatory functions for greatest/least prime factors;
- `prime_root(n)`: the prime base when the number is a prime power, otherwise the documented fallback;
- `prime_power(n)`: prime-power exponent indicator/result as defined in the POD;
- `perfect_power(n)`: exponent information for nontrivial perfect powers.

Read the individual POD entries when relying on sentinel values for negative cases; methods that return a number rather than a Boolean may use a documented fallback such as `1` or `n`.

### 5.3 Custom factorization strategies

`factor` accepts an optional block used to split composite cofactors. The block is a hook for a custom factor-finding strategy; it does not have to return certified primes, since the main factorization machinery may continue processing the returned factors.

```ruby
var factors = factor(10**120 - 10**40, {|cofactor|
    cofactor.ecm_factor
})
```

Use such a hook when a particular class of inputs is better served by a specialized routine. A factorization result should still be independently checked when it is used as a proof-critical result:

```ruby
var fs = n.factor_exp
say (fs.all {|pp| pp[0].is_prov_prime})
say (fs.prod_2d {|p,e| p**e } == n)
```

The exact destructuring style may vary with the installed Sidef version; the mathematical checks are primality of each base and reconstruction of $n$.

### 5.4 Factoring algorithms exposed by Sidef

Sidef exposes dedicated factor finders, including:

| Method | Intended situation |
|---|---|
| `trial_factor(n,limit)` | trial division by small factors |
| `factor_upto(n,limit)` | get all factors <= `limit` (reimplemented in 26.12 with tuned Rho/Brent, 2-pass ECM, and SIQS dispatch) |
| `fermat_factor(n,reps)` | factors close to one another (uses a mod-120 quadratic-residue wheel in 26.12) |
| `rho_factor(n,reps)`, `rho_brent_factor(n,reps)` | Pollard rho / Brent cycle method; useful for small factors |
| `pm1_factor(n,B)` | a factor whose predecessor is smooth |
| `pp1_factor(n,B)` | Williams $p+1$ method; useful when a factor has favorable group order |
| `ecm_factor(n,B1,curves)` | elliptic-curve method; often effective for moderate-size factors |
| `squfof_factor(n,reps)` | square-form factorization for suitable inputs |
| `qs_factor(n)` | quadratic sieve |
| `holf_factor(n,reps)` | Hart one-line factorization |
| `miller_factor(n,reps)`, `flt_factor(n,base,reps)` | specialized algebraic/Fermat-style factor attempts |
| `lucas_factor(n,reps)`, `fibonacci_factor(n,bits)`, `pell_factor(n,reps)` | recurrence-based and algebraic factor attempts |
| `cyclotomic_factor(n,bases...)`, `germain_factor(n)`, `chebyshev_factor(n,B,x)`, `special_factor(n,effort)` | structured identities and special forms (`chebyshev_factor` adds Stage 2 BSGS and `lucasvmod` in 26.12; `special_factor` uses bounded LRU caches and tuned heuristics) |

These methods are factor finders, not equally effective general-purpose algorithms. `factor` dispatches among methods and performs the broader workflow (relying on `Math::Prime::Util::GMP::factor()` rather than PARI/GP or YAFU in 26.12); the specialist methods are useful for research experiments and inputs with known structure. Their success depends on factor size, smoothness, and algebraic form.

---

## 6. Primality, prime generation, and prime counting

### 6.1 Do not conflate probable and proven primality

Primality APIs have different proof status. For research work, record which predicate was used:

| Method | Interpretation |
|---|---|
| `is_prob_prime` | probable-prime test; fast screening, not a certificate |
| `is_bpsw_prime` | Baillie–PSW-style probable-prime test |
| `is_strong_psp` | strong probable-prime test to a selected base |
| `is_prime` | Sidef's standard primality predicate; use its POD-defined guarantee for the installed version |
| `is_prov_prime` | asks for a provable-prime result |
| `is_ecpp_prime` | ECPP-based primality proving |
| `is_aks_prime` | AKS test; polynomial-time in the input length but usually not the practical choice |

For a proof-grade result on a large prime, use a proving path such as ECPP or `is_prov_prime`, and retain the generated certificate or output where the API exposes it. A probable-prime test is an excellent filter but must not be presented as a proof.

Other named tests include Lucas, strong Lucas, extra-strong/stronger Lucas, Frobenius, BPSW, Miller–Rabin, $n-1$ and $n+1$ methods, Lucas–Lehmer, and Proth tests. Methods in this area include `is_lucas_psp`, `is_lucasv_psp`, `is_strong_lucas_psp`, `is_stronger_lucas_psp`, `is_strongish_lucas_psp`, `is_frobenius_psp`, `is_bfsw_psp`, `is_nm1_prime`, `is_np1_prime`, `is_llr_prime`, `is_mersenne_prime`, and `is_proth_prime`.

### 6.2 Generate and navigate primes

```ruby
say primes(100)            # primes up to 100
say primes(100, 200)       # primes in an interval
say prime(100)             # the 100th prime (1-indexed; prime(0) is a special case)
say next_prime(10**18)
say prev_prime(10**18)
say 10.next_primes(100)
say 10.prev_primes(1000)
```

The family includes `primes`, `primes_each`, `next_prime`, `prev_prime`, `next_primes`, `prev_primes`, `prime`, `twin_primes`, `next_twin_prime`, `prime_cluster`, `pn_primes`, and prime-constellation helpers. Iterator forms are preferable when the result set is large and only a streaming computation is required.

For simultaneous prime values of linear forms $m a_i + b_i$ over an interval $[A, B]$, Sidef 26.12 reimplements `linear_forms_primes` (aliased as `linear_forms` and `sieve_linear_forms`) with packed CRT wheels and lazy prime expansion, and adds `linear_forms_first` (aliased as `linear_forms_primes_first` and `sieve_linear_forms_first`), which returns the first matching $m$ (or `nil` if none exists in $[A, B]$):

```ruby
say linear_forms_first(100, 500, [1, 0], [1, 2])             # 101
say linear_forms_first(100, 200, [2,-1], [4,-1], [6, -1])    # 117
```

### 6.3 Prime-counting and prime-sum functions

The prime-counting function is

$$
\pi(x) = \left|\{p \in \mathbb{P} : p \leq x\}\right|
$$

Sidef provides `primepi` (also `pi` in function/method context, `prime_count`, and `count_primes`). It can count primes up to a bound or in an interval, using the documented argument form. `Num.pi` remains the constant $\pi$.

```ruby
say primepi(1_000_000)
say primepi(1_000_000, 2_000_000)
say primes_sum(1_000_000)
```

The canonical prime-sum name is `primes_sum` (aliases include `prime_sum` and `sum_primes`). In Sidef 26.12, `sum_primes` automatically uses `Math::Prime::Util::GMP::primepowersum(n, k)` when available for much faster prime-power sums over ranges. Bounds are available through `primepi_lower`, `primepi_upper`, `prime_lower`, and `prime_upper`. Distinguish an exact count from a proven lower or upper bound and from an asymptotic approximation such as `li(x)`.

Sidef also provides Legendre's partial sieve-counting function `legendre_phi`, prime-power counts/sums, and counts of almost-primes and selected prime families. For large-scale counting, optional external programs may be enabled (see Section 18).

### 6.4 Prime-related families

Sidef includes generators, counters, and predicates for many structured sets. Important examples are:

- semiprimes and sphenic numbers: `semiprimes`, `semiprime`, `semiprime_count`, `sphenic`, `sphenic_count`;
- $k$-almost-primes / omega-primes: `almost_primes`, `almost_prime_count`, `omega_primes`, `omega_prime_count`, `nth_omega_prime`, `next_omega_prime` (in Sidef 26.12, `is_almost_prime` and `is_omega_prime` use `factor_upto` and support more aggressive ECM factoring when `Num!USE_CONJECTURES` is enabled);
- prime powers: `prime_powers`, `prime_power_count`, `nth_prime_power`, `next_prime_power`;
- squarefree semiprimes and squarefree almost-primes;
- Fermat pseudoprimes, strong Fermat pseudoprimes, and squarefree variants;
- Carmichael, strong Carmichael, and Lucas–Carmichael numbers;
- twin primes and prime clusters;
- Sophie Germain, safe, sexy, balanced, emirp, Gaussian-prime, and other named prime classes.

For pseudoprime work, Sidef has detectors such as `is_psp`, `is_strong_psp`, `is_euler_psp`, `is_abs_euler_psp`, `is_over_psp`, `is_underwood_psp`, `is_vpsp`, `is_super_psp`, and many Lucas/Fibonacci/Pell/Perrin variants. Generators such as `fermat_psp`, `strong_fermat_psp`, `carmichael`, `lucas_carmichael`, and their `*_each` forms should be preferred over brute-force scanning when they match the research question (and received significant speedups in Sidef 26.12).

The API includes many more named variants; consult the prime and pseudoprime headings in the `Number` POD rather than assuming every member of a family has identical arguments or return semantics.

---

## 7. Divisors and multiplicative arithmetic functions

### 7.1 Enumerating and reducing over divisors

For $n = \prod p_i^{e_i}$, the divisor count and divisor sum are

$$
\tau(n)=\prod_i(e_i+1),\qquad
\sigma_k(n)=\prod_i(1+p_i^k+\cdots+p_i^{ke_i}).
$$

Sidef supplies `divisors`, `divisors_each`, `divisors_map`, `divisors_sum`, `divisors_prod`, `sigma`, `sigma0`, and `tau`:

```ruby
say 36.divisors
say 36.tau                 # 9
say 36.sigma               # 91
say 36.sigma(2)            # sum of squares of divisors
say 36.proper_divisors
say 36.aliquot             # sum of proper divisors

say 720.divisors_sum {|d| euler_phi(d)}
say 720.divisors_prod {|d| d**2}
```

For large $n$, do not enumerate all divisors merely to compute a multiplicative sum. Use the factorization formula or a direct arithmetic-function method. Enumeration is appropriate when each divisor itself is needed, or when the summand does not factor locally.

### 7.2 Specialized divisor systems

The API includes many restricted divisor families:

| Family | Typical methods |
|---|---|
| Unitary divisors ($\gcd(d,n/d)=1$) | `udivisors`, `usigma`, `usigma0`, `usigma_sum`, `usigma0_sum`, `usigma_inverse` |
| Squarefree divisors | `squarefree_divisors`, `squarefree_sigma`, `squarefree_udivisors`, `squarefree_usigma`, `squarefree_usigma0` |
| Square divisors | `square_divisors`, `square_sigma`, `square_sigma0`, `square_udivisors`, `square_usigma`, `square_usigma0` |
| Cube divisors | `cube_divisors`, `cube_sigma`, `cube_sigma0`, `cube_udivisors`, `cube_usigma`, `cube_usigma0` |
| Cubefree and cubefull divisors | `cubefree_divisors`, `cubefree_sigma`, `cubefree_sigma0`, `cubefree_udivisors`, `cubefree_usigma`, `cubefree_usigma0`; `cubefull_divisors`, `cubefull_sigma`, `cubefull_sigma0`, `cubefull_udivisors`, `cubefull_usigma`, `cubefull_usigma0` |
| Powerful / squarefull divisors | `powerful_divisors`, `powerful_sigma`, `powerful_sigma0`, `powerful_udivisors`, `powerful_usigma`, `powerful_usigma0`; corresponding `squarefull_*` methods |
| $k$-powerfree divisors | `powerfree_divisors`, `powerfree_sigma`, `powerfree_sigma0`, `powerfree_udivisors`, `powerfree_usigma`, `powerfree_usigma0` |
| Prime-power and prime divisors | `prime_power_divisors`, `prime_power_sigma`, `prime_power_sigma0`, `prime_power_udivisors`, `prime_power_usigma`, `prime_power_usigma0`, `prime_divisors`, `prime_udivisors`, `prime_sigma`, `prime_sigma0`, `prime_usigma`, `prime_usigma0`, `pp_divisors`, `pp_udivisors` |
| Exponential and infinitary divisors | `edivisors`, `esigma`, `esigma0`, `nedivisors`, `nesigma`, `nesigma0`; `idivisors`, `isigma`, `isigma0`, `isigma_sum`, `isigma0_sum`, `nidivisors`, `nisigma`, `nisigma0` |
| Bi-unitary and related systems | `bdivisors`, `bsigma`, `bsigma0`, `bsigma_sum`, `bsigma0_sum`, `nbdivisors`, `nbsigma`, `nbsigma0`, `nbsigma_sum`, `nbsigma0_sum`, `nudivisors`, `nusigma`, `nusigma0` |
| Other restricted divisors | `power_divisors`, `power_sigma`, `power_sigma0`, `power_udivisors`, `power_usigma`, `power_usigma0`, `antidivisors`, `antidivisor_sum`, `antidivisor_count` |

The alias `squarefree_sigma0` is documented for `usigma0`; it counts squarefree divisors because squarefree divisors and unitary divisors have the same count. A large part of Sidef's arithmetic-function API consists of consistent variants of `divisors`, `sigma`, and `sigma0` for a particular divisor system. The prefixes describe the restriction; the suffixes usually identify the object being returned or reduced. Check the POD for exact definitions (especially the less standard bi-unitary, exponential, infinitary, and antidivisor conventions).

### 7.3 Inverse divisor problems

Sidef includes inverse routines for several arithmetic functions, such as `sigma_inverse`, `tau_inverse`, `next_tau_inverse`, `prev_tau_inverse`, `bigomega_inverse`, `omega_inverse`, `phi_inverse`, `psi_inverse`, `usigma_inverse`, and `lambda_inverse`, together with length/minimum/maximum/sum variants where available.

These functions answer questions of the form

$$
\{n:f(n)=m\},
$$

or count, bound, or summarize the inverse image. They are often much more efficient than scanning all integers, but the result may still be large. The 26.09 release added inverse Carmichael-lambda functions (`lambda_inverse`, `lambda_inverse_len`, `lambda_inverse_min`, `lambda_inverse_max`).

### 7.4 Euler's totient and related functions

Euler's totient is multiplicative and has the prime-power formula

$$
\varphi(p^a)=p^{a-1}(p-1).
$$

For a factorization `n.factor_exp`, Sidef can compute it directly:

```ruby
say euler_phi(360)
say 360.phi
say 360.factor_prod {|p, e| (p-1) * p**(e-1)}
```

Useful identities include

$$
\sum_{d\mid n}\varphi(d)=n,
\qquad
\varphi(n)=n\prod_{p\mid n}\left(1-\frac1p\right).
$$

Carmichael's function `lambda(n)` is the exponent of the multiplicative group $(\mathbb{Z}/n\mathbb{Z})^\times$. It satisfies $\lambda(n) \mid \varphi(n)$, and equality holds exactly when that group is cyclic. For odd prime powers, $\lambda(p^a)=\varphi(p^a)$; for powers of two, $\lambda(2)=1$, $\lambda(4)=2$, and $\lambda(2^a)=2^{a-2}$ for $a\ge 3$. `znprimroot(n)` and `is_primitive_root(a,n)` concern existence and generators of cyclic unit groups.

Further totient-like functions include:

- `jordan_totient(n,k)` — Jordan's $J_k(n)$, with $\sum_{d\mid n} J_k(d)=n^k$;
- `psi(n)` — Dedekind psi function;
- `bphi`, `iphi`, `uphi`, `nuphi` — totient analogues for bi-unitary, infinitary, unitary, and related divisor systems;
- `schemmel_totient(n,k)` — Schemmel's totient (added in 26.09);
- $\mathrm{cototient}(n) = n-\varphi(n)$ and its partial sum;
- `phi_inverse`, `is_totient`, and inverse/partial-sum helpers.

### 7.5 Möbius, Liouville, Mangoldt, and related functions

```ruby
say moebius(30)             # μ(30)
say mobius_range(1, 100)
say mertens(1000)           # Σ_{n≤1000} μ(n)

say liouville(36)           # λ_L(36), Liouville function
say mangoldt(64)            # von Mangoldt Λ(64)
say pillai(12)
say ramanujan_sum(12, 5)
```

The Möbius function is multiplicative, with $\mu(n)=0$ when a squared prime divides $n$, and $\mu(n)=(-1)^{\omega(n)}$ when $n$ is squarefree. The Mertens function is its summatory function. Sidef's spelling is `moebius` (with the alias documented by the POD); `mobius_range` computes values over an interval.

Do not confuse the Liouville function, often also denoted by $\lambda$ in analytic number theory, with the Carmichael function `lambda(n)`. Sidef names the Liouville function `liouville` and the Carmichael function `lambda`.

The von Mangoldt function `mangoldt(n)` is $\log p$ when $n$ is a positive power of a prime $p$, and zero otherwise. `exp_mangoldt(n)` is the exponentiated von Mangoldt function ($e^{\Lambda(n)}$); `exp_mangoldt_sum` is its partial sum, not the ordinary Chebyshev function. `pillai` and `ramanujan_sum` expose two further classical arithmetic functions useful in divisor identities and expansions.

Other multiplicative and additive statistics include `omega`, `bigomega`, `sopf`, `sopfr`, `rad`, `liouville_sum`, `omega_sum`, `bigomega_sum`, `sopf_sum`, and `sopfr_sum`.

### 7.6 Integer classification by divisor sums

Sidef includes tests for perfect, abundant, deficient, primitive abundant, amicable, pseudoperfect, weird, Zumkeller, practical, and hyperperfect numbers:

```ruby
say 28.is_perfect
say 12.is_abundant
say 15.is_deficient
say 20.is_pseudoperfect
say 70.is_weird
say is_amicable(220, 284)   # true; the predicate compares both members of the pair
say 6.is_hyperperfect
```

The defining conditions differ: for example, abundance depends on $\sigma(n)>2n$, while pseudoperfectness asks whether a subset of proper divisors sums to $n$. A fast classification predicate should be preferred to constructing all subsets unless the actual subset representation is part of the task.

---

## 8. Dirichlet convolution, inversion, and summatory functions

### 8.1 Dirichlet convolution

For arithmetic functions $f$ and $g$, the Dirichlet convolution is

$$
(f*g)(n)=\sum_{d\mid n}f(d)g(n/d).
$$

It is the natural multiplication law for multiplicative functions. Sidef provides `dconv` and related helpers; the exact calling convention is described in the `Number` POD.

Several central identities become short computations:

$$
\varphi=\mu*\mathrm{id},\qquad
\mathbf{1}*\varphi=\mathrm{id},\qquad
\mathrm{id}*\mu=\varphi,
$$

where $\mathbf{1}(n)=1$ and $\mathrm{id}(n)=n$.

```ruby
# The divisor identity Σ_{d|n} φ(d) = n
say 100.of {|n|
    sum(n.divisors, {|d| euler_phi(d)}) == n
}

# Verify φ(n) = Σ_{d|n} μ(d) * n/d for selected n
say (1..100).all {|n|
    sum(n.divisors, {|d| moebius(d) * (n/d)}) == euler_phi(n)
}
```

The examples above intentionally prioritize transparency. For a large interval, use vector/range methods or a sieve instead of repeatedly factoring each input.

### 8.2 Möbius inversion

If

$$
F(n)=\sum_{d\mid n}f(d),
$$

then

$$
f(n)=\sum_{d\mid n}\mu(d)F(n/d).
$$

This is the standard way to invert divisor-sum relations. When the transform is applied to an entire range, an arithmetic sieve often computes all values more efficiently than independent calls to `divisors`.

Sidef's `moebius_inverse` is a named inverse operation in the arithmetic-function family. Use it where its exact convention matches the desired transform; otherwise implement the formula explicitly so that the indexing and summation range are unambiguous.

### 8.3 Summatory functions and sublinear evaluation

Sidef includes partial sums such as `totient_sum`, `sigma_sum`, `sigma0_sum`, `usigma_sum`, `liouville_sum`, `mertens`, `omega_sum`, `bigomega_sum`, `exp_mangoldt_sum`, and others. All use sublinear recurrences or quotient grouping instead of a linear scan.

A standard technique is to group values of $\lfloor n/k \rfloor$. The quotient is constant on intervals

$$
\left[k,\left\lfloor\frac{n}{\lfloor n/k\rfloor}\right\rfloor\right],
$$

which reduces the number of distinct recursive arguments to $O(\sqrt{n})$ for many summatory identities. Sidef's built-in summatory methods should be preferred when available; the method's own complexity and cache behavior should be checked in the POD.

For example, the summatory totient satisfies

$$
\Phi(n)=\sum_{m\le n}\varphi(m)
=\frac12\left(1+\sum_{k=1}^{n}\mu(k)\left\lfloor\frac nk\right\rfloor^2\right),
$$

and asymptotically $\Phi(n) \sim 3n^2/\pi^2$. The asymptotic is useful for estimating scale, not a substitute for the exact sum.

---

## 9. Modular arithmetic and congruence problems

### 9.1 Scalar modular operations

For isolated computations, use the scalar modular helpers:

```ruby
say expmod(7, 1000, 101)       # 7^1000 mod 101
say invmod(17, 100)            # inverse when it exists
say addmod(12, 34, 101)
say mulmod(12, 34, 101)
say submod(12, 34, 101)
```

The API also has fused operations such as `addmulmod`, `muladdmod`, `mulsubmod`, `muladdmulmod`, and `submulmod`. They combine several operations under one modulus and can avoid building unnecessarily large intermediate integers.

Use `invmod(a,m)` only when the inverse exists, equivalently when $\gcd(a,m)=1$. Modular division is multiplication by an inverse, not ordinary integer division followed by a remainder:

```ruby
# Solve 17*x == 1 (mod 100)
var x = invmod(17, 100)
say (17*x) % 100
```

`divmod(a,b)` without a modulus is Euclidean quotient/remainder. A modular division helper with a third modulus argument, where documented, computes $a \cdot b^{-1} \pmod{m}$ and therefore also requires the denominator to be a unit.

### 9.2 The `Mod` type

`Mod(a,m)` represents the residue class $a \bmod m$. It stores the modulus with the residue and automatically reduces arithmetic results:

```ruby
var a = Mod(13, 19)
var b = Mod(-3, 7)

say (a + 15)
say (a * 99)
say (Mod(2, 1000)**100)

say Mod(3, 7).inv
say Mod(4, 13).sqrt
say Mod(2, 7).znorder
```

`Mod` is a ring object. It is a **field only when the modulus is prime**. Even for a composite modulus, nonzero elements may be zero divisors and need not be invertible. Sidef raises an error when division or `.inv` is requested for a non-unit.

Useful properties and methods include `modulus`, `to_n`/`lift`, `inv`, `sqrt`, `znorder`, arithmetic operators, modular powers, and sequence operations. `.sqrt` returns one square root; use `sqrtmod_all` when all residue roots are required.

### 9.3 Chinese remainder theorem

`chinese` combines compatible modular conditions represented by `Mod` objects:

```ruby
# x = 2 (mod 3), x = 3 (mod 5), x = 2 (mod 7)
var x = chinese(Mod(2, 3), Mod(3, 5), Mod(2, 7))
say x                 # Mod(23, 105)
```

The pairwise-coprime case has a unique residue modulo the product. For non-coprime moduli, compatibility must be checked: the residues must agree modulo the gcd of each pair of moduli. Verify the returned modulus as well as the representative when using generalized CRT.

### 9.4 Orders, primitive roots, and discrete logarithms

For a unit $a \bmod n$, `znorder(a,n)` computes the multiplicative order. `znprimroot(n)` finds a primitive root when the group of units is cyclic; `is_primitive_root(a,n)` tests a candidate. `znlog(a,g,n)` solves the discrete logarithm congruence when a solution exists.

```ruby
say znorder(2, 7)                 # 3
say is_primitive_root(3, 7)
say znprimroot(17)

# Solve g^k = a (mod n), if the discrete logarithm exists.
say znlog(8, 2, 13)
```

A primitive root modulo $n$ exists exactly for $n=1,2,4,p^k,2p^k$ with odd prime $p$. Discrete logarithm algorithms can be expensive; choose a method based on factorization of the group order and the subgroup in which the solution is sought.

### 9.5 Congruence solvers and modular roots

Sidef provides `solve_lcg` and `solve_lcg_all` for linear congruences, and `solve_quadratic_mod` / `solve_cubic_mod` for polynomial congruences of degree two and three:

```ruby
# 5*x == 2 (mod 11)
say solve_lcg(5, 2, 11)

# x^2 - 1 == 0 (mod 13)
say solve_quadratic_mod(1, 0, -1, 13)

# x^3 - 1 == 0 (mod 13)
say solve_cubic_mod(1, 0, 0, -1, 13)
```

`solve_lcg(n,r,m)` returns the smallest solution of $nx \equiv r \pmod m$ when solvable; `solve_lcg_all` returns all residue-class solutions. A linear congruence is solvable precisely when $\gcd(n,m)$ divides $r$.

For modular roots, use `rootmod`, `rootmod_all`, `sqrtmod`, and `sqrtmod_all`. The `*_all` variants return all roots (or an empty array when none exist), while a single-root method is intended when one representative suffices. For an arbitrary polynomial, `Polynomial.roots_mod(m)` returns all distinct roots modulo $m$:

```ruby
var f = Polynomial([1, 0, -1])
say f.roots_mod(7)      # roots of x^2 - 1 modulo 7
```

The cubic modular solver has restrictions documented in the POD (in particular, certain coefficients and constants must be invertible modulo $m$). An empty result can therefore mean either no roots or that the required transformation is not available; inspect the documented preconditions before interpreting it as a mathematical non-solvability proof.

### 9.6 Modular tetration

Sidef provides `tetration_mod(a,k,m)` (alias `tetrationmod`) for modular tetration. In Sidef 26.12, it uses memoization and `carmichael_lambda` (replacing `euler_phi`) to reduce recursion depth. Tetration grows much faster than exponentiation, so this dedicated routine is preferable to constructing the integer tower and then reducing it. The precise height convention and edge cases are specified in the current POD; check them before using small heights or non-coprime bases.

---

## 10. Quadratic residues, symbols, and local methods

### 10.1 Legendre, Jacobi, and Kronecker symbols

Sidef provides:

- `legendre(a,p)` for the Legendre symbol $(a/p)$ with odd prime denominator;
- `jacobi(a,n)` for odd positive denominator $n$;
- `kronecker(a,n)` for the extension to general integer denominators;
- `hilbert(a,b,p)` for the Hilbert symbol over a local field (available in the 26.08+ line);
- `qnr(p)` to find a quadratic non-residue under the API's specified modulus convention.

Quadratic reciprocity is often the right tool for reducing a large Legendre-symbol computation to smaller arguments:

$$
\left(\frac pq\right)\left(\frac qp\right)
=(-1)^{(p-1)(q-1)/4}
$$

for distinct odd primes $p,q$. The Jacobi symbol is multiplicative in its numerator and denominator, but $(a/n)=1$ for composite $n$ does **not** imply that $a$ is a square modulo $n$.

### 10.2 Discriminants and quadratic forms

`coredisc(n)` returns the fundamental discriminant associated with the quadratic field $\mathbb{Q}(\sqrt{n})$. `reduce_quadratic_form(A,B,C)` performs Gauss reduction for positive-definite binary quadratic forms. `solve_quadratic_form(d,n)` solves $x^2+dy^2=n$ (Cornacchia-style); `solve_binary_quadratic_form(A,B,C,n)` solves $Ax^2+Bxy+Cy^2=n$ within the supported class; and `solve_ternary_quadratic_form(a,b,c,n)` handles the documented diagonal ternary forms.

The form solvers have domain and sign conventions. Do not silently generalize their output to indefinite forms or arbitrary ternary forms. Check each POD entry for restrictions and whether variables are returned up to signs, permutations, or equivalence.

`dedekind_sum(h,k)` is also available. Dedekind sums occur in the transformation law of the Dedekind eta function and in reciprocity identities; they are not the same thing as the Dedekind psi arithmetic function `psi(n)`.

### 10.3 Hensel lifting as a research pattern

Suppose $f(x_0) \equiv 0 \pmod{p^k}$ and $f'(x_0)$ is a unit modulo $p$. A simple-root lift to modulus $p^{k+1}$ is obtained by writing

$$
x_{k+1}=x_k+t p^k,\qquad
t\equiv-\frac{f(x_k)}{p^k}\,f'(x_k)^{-1}\pmod p.
$$

A Sidef implementation can use exact integer arithmetic, modular inverse, and a polynomial evaluation:

```ruby
func hensel_step(f, df, x, p, k) {
    var pk = p**k
    var m  = pk*p
    var correction = -((f.eval(x) // pk) * invmod(df.eval(x), p)) % p
    (x + correction*pk) % m
}
```

This illustrative routine assumes `f.eval(x)` is divisible by $p^k$ and `df.eval(x)` is invertible modulo $p$. It is not a complete Hensel-lifting implementation for multiple roots or singular cases. The nonsingular condition is what makes the lifted root unique in the corresponding residue class.

---

## 11. Recurrences, Lucas sequences, and special integer sequences

### 11.1 Fibonacci and Lucas numbers

For a large index, use the direct sequence methods rather than iterating from zero:

```ruby
say fibonacci(1000)
say fibmod(10**12, 1_000_000_007)
say lucas(1000)
say lucas_mod(10**12, 1_000_000_007)
```

`fibonacci(n,k)` generalizes the recurrence order; aliases and specialized forms include `tribonacci`, `tetranacci`, and their modular or inverse helpers. `pisano_period(m)` gives the period of Fibonacci numbers modulo $m$.

### 11.2 Lucas U and V sequences

With parameters $P,Q$, the conventional Lucas sequences satisfy

$$
U_0=0,\quad U_1=1,\qquad U_n=P U_{n-1}-Q U_{n-2},
$$

$$
V_0=2,\quad V_1=P,\qquad V_n=P V_{n-1}-Q V_{n-2}.
$$

Sidef provides `lucasU(P,Q,n)`, `lucasV(P,Q,n)`, and modular forms `lucasUmod(P,Q,n,m)`, `lucasVmod(P,Q,n,m)`, and `lucasUVmod(P,Q,n,m)`:

```ruby
say lucasU(1, -1, 20)         # Fibonacci(20)
say lucasU(2, -1, 20)         # Pell(20)
say lucasV(1, -1, 20)         # Lucas(20)
say lucasUVmod(1, -1, 10**12, 1_000_000_007)
```

The sign of $Q$ is a common source of errors. The recurrence used here is `P*previous - Q*previous_previous`; Fibonacci is therefore $(P,Q)=(1,-1)$, and Pell is $(2,-1)$.

### 11.3 Recurrences through `Quadratic`

A quadratic relation

$$
t^2=p+qt
$$

encodes a second-order recurrence $U_n=q U_{n-1}+p U_{n-2}$. Powers of $t$ can therefore compute recurrence terms by binary exponentiation. For $p=q=1$, $t^2=t+1$, and the coefficient of $t$ in $t^n$ is $F_n$:

```ruby
var t = Quadratic(0, 1, 1, 1)
say (t**1000).b
say (t**1000).trace
```

This technique is useful when a recurrence is naturally represented by an algebraic root. It also works modulo an integer with `powmod`, avoiding enormous intermediate terms.

### 11.4 Named sequences and polynomial families

Sidef supplies methods for many classic sequences, including:

- Fibonacci, Lucas, Pell, Pell–Lucas, Jacobsthal, Jacobsthal–Lucas, Perrin, Padovan, Tribonacci, Tetranacci, and Collatz iteration;
- Bernoulli, Euler, Genocchi, tangent, secant, Bell, Catalan, Motzkin, Fubini, and Stirling numbers;
- Chebyshev, Legendre, Hermite, Laguerre, and Bernoulli polynomials;
- polygonal, centered polygonal, pyramidal, centered pyramidal, and related figurate numbers;
- Ramanujan tau values, Fibbinary numbers, Zeckendorf representations, and the Fusc sequence.

The API includes `bernoulli_numbers`, `bernoulli_polynomial`, `euler_numbers`, `euler_polynomial`, `chebyshevT`, `chebyshevU`, `legendreP`, `hermiteH`, `hermiteHe`, `laguerre`, `faulhaber`, `polygonal`, `pyramidal`, `centered_polygonal`, and their root/inverse or modular variants. If the argument is omitted where the POD allows it, several polynomial families return a `Polynomial` object rather than a value at a point.

---

## 12. Continued fractions and Diophantine equations

### 12.1 Continued fractions and convergents

`cfrac` computes a continued-fraction expansion; `convergents` converts an expansion into its rational convergents. `rat_approx` gives a rational approximation to a real value, while `sqrt_cfrac` and the `sqrt_cfrac_period*` family expose the periodic continued fraction of a quadratic surd. In Sidef 26.12, `as_cfrac` (for high-precision floats) and `Array.num2cfrac` are significantly faster.

```ruby
var cf = sqrt(12).cfrac
say cf
say cf.convergents

say sqrt_cfrac_period(61)
say sqrt_cfrac_period_len(61)
```

For a quadratic irrational $\sqrt{D}$, the continued fraction is periodic. Its convergents give exceptionally good rational approximations and provide the standard route to Pell equations. Use integer square-root and remainder methods to detect the square part of $D$ before asking for a periodic expansion.

### 12.2 Pell equations

The Pell equation

$$
x^2-Dy^2=N
$$

is a norm equation in $\mathbb{Q}(\sqrt{D})$. For $N=1$, powers of a fundamental unit generate solutions; for $N=-1$, a solution exists only for those $D$ whose continued-fraction period has the appropriate parity. Generalized $N$ can have several inequivalent solution classes, so a single “first solution” routine is not a complete description.

Sidef's `solve_pell(D,N=1)` is the full LMM-style solver added in 26.08; it returns fundamental solution classes and supports cases where $\gcd(D,N) \ne 1$:

```ruby
say solve_pell(2)          # fundamental solutions for x^2 - 2*y^2 = 1
say solve_pell(2, -1)      # fundamental solutions for x^2 - 2*y^2 = -1
say solve_pell(13, 4)
```

For $D=2$, $1+\sqrt{2}$ has norm $-1$, not $+1$:

$$
N(1+\sqrt2)=1^2-2\cdot1^2=-1.
$$

Its square $3+2\sqrt{2}$ has norm $+1$. The corresponding sequence of powers alternates the norm sign. This distinction matters when labelling the fundamental positive- or negative-Pell solution.

### 12.3 Thue equations: know the bound

Sidef provides `solve_thue(D,k,N=1,bound=10^6,first_only=false)` for the binomial equation

$$
x^k-Dy^k=N,\qquad 1\le y\le \text{bound}.
$$

```ruby
say solve_thue(5, 4)          # [[3, 2]]: 3^4 - 5*2^4 = 1
say solve_thue(2, 4, -1)      # [[1, 1]]
```

This is a **bounded search**: for each $y$ it tests whether $Dy^k+N$ is a perfect $k$-th power. It is not a complete algorithm for arbitrary Thue equations, and an empty result proves only that no solution exists within the searched range. The POD notes a theorem that makes `first_only` safe for the stated special case $k\ge 3$ and $N=\pm 1$; do not generalize that guarantee.

### 12.4 Sums of squares, cubes, and quadratic forms

Sidef includes direct solvers and counters for common representation problems:

```ruby
say sum_of_squares(99025)
say sum_of_cubes(1729)
say squares_r(2**32 + 1, 5)              # number of ways to write n as a sum of 5 squares
say solve_quadratic_form(13, 97)         # x^2 + 13*y^2 = 97
say primitive_pythagorean_triples(100)
```

`sum_of_squares(n)` returns representations $n=x^2+y^2$ under a fixed nonnegative ordering convention. `squares_r(n, k)` counts the number of representations of $n$ as a sum of $k$ squares; in Sidef 26.12, `squares_r(n, 3)` uses a generalized formula for all positive $n$ (not only squarefree values), and `squares_r(n, 5)` and `squares_r(n, 7)` are much faster (especially for small `core(n)` or when `Num!USE_PARI_GP = true`). `sum_of_cubes(n)` returns integer pairs solving $x^3+y^3=n$. `sum_of_polygonals(n,k)` finds representations as a sum of two $k$-gonal numbers. `primitive_pythagorean_triples(limit)` generates primitive triples under the documented perimeter bound.

For more general forms, use `solve_binary_quadratic_form` and `solve_ternary_quadratic_form` with their documented domain restrictions. The returned list is not necessarily a list of equivalence classes of forms; it is a list of integer representations in the convention of that routine.

---

## 13. Polynomial algebra

### 13.1 Constructing polynomials

`Polynomial` represents sparse univariate polynomials with arbitrary-precision `Number` coefficients. Array constructors use **descending degree order**:

```ruby
var f = Polynomial([1, 0, -1])       # x^2 - 1
var g = Polynomial([1, -2, 1])       # x^2 - 2*x + 1
var h = Polynomial(5)                # x^5
var s = Polynomial(7 => 3, 2 => 10)  # 3*x^7 + 10*x^2
var q = Polynomial("3*x^2 + 2*x + 1")
var r = Polynomial.from_roots(1, 2, 3) # (x-1)*(x-2)*(x-3)
```

The sparse key/value form is preferable when exponents are large and most coefficients are zero. Array form is concise for dense polynomials. In Sidef 26.12, the static class method `Polynomial.from_roots(r1, r2, ...)` builds the monic polynomial $(x-r_1)(x-r_2)\cdots(x-r_n)$ from its roots (returning the constant polynomial `1` when called with no arguments). For exact symbolic work, use exact integer or rational coefficients.

### 13.2 Arithmetic, division, and quotient rings

The usual operators perform polynomial arithmetic:

```ruby
var f = Polynomial([1, 0, -1])
var g = Polynomial([1, -1])

say f + g
say f * g
say f.divmod(g)            # quotient and remainder
say f / g                  # exact quotient when remainder is zero
say f % g                  # remainder
say f.powmod(100, Polynomial([1, 0, 1]))
```

For `divmod`, the quotient and remainder satisfy $f = qg + r$ and $\deg(r)<\deg(g)$. `//` returns the quotient alone. If polynomial division is not exact, `/` returns a `Fraction` representing a rational function rather than silently discarding the remainder.

### 13.3 Calculus, evaluation, and roots

```ruby
var f = Polynomial([1, 0, -3, 2])
say f.degree
say f.coeff(2)
say f.exponents
say f.derivative
say f.eval(2)
say f.compose(Polynomial([1, 1]))
```

Evaluation uses Horner-style evaluation in the current implementation. `compose(g)` computes $f(g(x))$, whereas `eval(a)` substitutes a scalar value.

`newton_method(x0,df)` performs numerical Newton iteration. `roots` is a numerical root-finding routine: it can miss repeated roots and its output is not an exact algebraic certificate. For modular equations, use the exact modular root routine:

```ruby
say Polynomial([1, 0, -1]).roots_mod(7)
```

`roots_mod(m)` returns all distinct residue classes solving $f(x) \equiv 0 \pmod m$ under the documented implementation. This is often the right tool for local congruence conditions.

### 13.4 GCD, Bézout identities, and square-free parts

The polynomial Euclidean algorithm provides `gcd`, `gcdext`, and `lcm`:

```ruby
var f = Polynomial([1, 0, -1])
var g = Polynomial([1, -1])
var (d, u, v) = f.gcdext(g)
say (u*f + v*g == d)
```

`gcdext` returns five values $(g,u,v,a_1,b_1)$; destructuring the first three is sufficient for the Bézout identity. The remaining cofactors are described in the POD.

Other structural methods include `content`, `primitive_part`, `normalize_to_monic`, `is_monic`, `is_squarefree`, and `squarefree_part`. For a polynomial over a characteristic-zero field, square-freeness is detected by $\gcd(f,f')=1$. Over a field of positive characteristic, the derivative can vanish for nonconstant polynomials (for example $x^p$), so derivative-based checks must be interpreted in the coefficient field's characteristic.

### 13.5 `PolynomialMod`: polynomial quotients and coefficient fields

`PolynomialMod` implements polynomial arithmetic with modular reduction. Its most common use is a quotient ring

$$
R[x]/(m(x)),
$$

where $m(x)$ is a fixed modulus polynomial. The two coefficient arrays use descending degree order:

```ruby
# Q[x] / (x^2 + 1)
var i = PolynomialMod([0, 1], [1, 0, 1])
say (i**2)                # -1 modulo x^2 + 1
say (i**4)                # 1 modulo x^2 + 1

var a = PolynomialMod([3, 2, 1], [1, 0, 1])
var b = PolynomialMod([2, 1], [1, 0, 1])
say (a*b)
say a.modulus
say a.to_poly
```

The constructor's final argument is the modulus. Ordinarily it is a polynomial (either an array of coefficients or a `Polynomial` object). There is also an important scalar-modulus mode: when the final argument is a prime $p$, the object represents a polynomial in $\mathrm{GF}(p)[x]$, with coefficients reduced modulo $p$:

```ruby
# Polynomial arithmetic over GF(5)[x]; the scalar modulus is the coefficient modulus.
var f = PolynomialMod([1, 0, -1], 5)   # x^2 - 1 over GF(5)
say f.factor_exp                       # factorization over GF(5)[x]
```

This scalar-prime mode is specifically what enables the documented `factor` and `factor_exp` methods, which use finite-field polynomial factorization (Cantor–Zassenhaus). Those factorization methods require a scalar prime modulus; they do not factor polynomials in a quotient by a polynomial modulus.

For an extension field such as $\mathrm{GF}(p^n)$, the mathematical construction is $\mathrm{GF}(p)[x]/(m(x))$, with $m$ irreducible of degree $n$. The polynomial modulus alone does not impose coefficient reduction modulo $p$: coefficients supplied to the quotient construction must themselves belong to the intended coefficient field (for example, by using `Mod(c,p)` values). The POD's $\mathrm{GF}(2^4)$ example uses an irreducible polynomial and coefficients in $\mathrm{GF}(2)$; preserve that coefficient-field condition when adapting it. A quotient over $\mathbb{Q}$ such as $\mathbb{Q}[x]/(x^2+1)$ is a different algebra, isomorphic to $\mathbb{Q}(i)$.

The quotient is a field only if the coefficient ring is a field and the modulus polynomial is irreducible over it. If the polynomial is reducible, the quotient generally has zero divisors and is not a field. Do not infer field structure merely from the class name.

### 13.6 Inverses and polynomial CRT

An element $f \bmod m$ is invertible exactly when $\gcd(f,m)=1$ in the relevant polynomial ring. Sidef computes an inverse using the extended Euclidean algorithm:

```ruby
var a = PolynomialMod([2, 1], [1, 0, 0, 1])
say a.inv
say (a * a.inv == 1)
```

`PolynomialMod` supports arithmetic, powers, `powmod`, `divmod`, `gcd`, `gcdext`, `lcm`, `inv`, evaluation, and a polynomial Chinese remainder operation. Its `chinese` method is an **instance method** and combines objects with different polynomial moduli. It is separate from integer CRT using `chinese(Mod(...),...)`.

Do not treat every quotient as a field. In a quotient by a reducible polynomial, nonzero zero-divisors can exist and the inverse may fail. `inv` is a unit test implemented through the polynomial gcd condition, not a general “divide by every nonzero element” operation.

---

## 14. Algebraic number theory with `Gauss` and `Quadratic`

Sidef's algebraic types are practical representations for certain low-degree rings. They are valuable for exact experiments with norms, traces, units, recurrences, and prime splitting. They do **not** constitute a full computer algebra system for arbitrary number fields: in particular, these classes do not automatically provide a general ideal class group, integral-basis computation, ideal factorization, or certified unit-group computation for every number field.

### 14.1 `Gauss`: Gaussian integers

`Gauss(a,b)` represents $a+bi$ in $\mathbb{Z}[i]$:

```ruby
var z = Gauss(3, 4)
say z.norm           # 25 = 3^2 + 4^2
say z.conj           # 3 - 4i
say z * z.conj
say z.factor
say z.factor_exp
say z.gcd(Gauss(2, 1))
say z.is_coprime(Gauss(2, 1))
```

The Gaussian norm is

$$
N(a+bi)=a^2+b^2,
$$

and is multiplicative. The units are $\pm 1, \pm i$. Since $\mathbb{Z}[i]$ is Euclidean with respect to the norm, it is a UFD and the Gaussian gcd/factorization routines are mathematically natural.

A Gaussian integer $a+bi$ is Gaussian prime precisely in the following cases:

1. one coordinate is zero and the absolute value of the other is a rational prime congruent to $3 \bmod 4$; or
2. both coordinates are nonzero and $a^2+b^2$ is a rational prime.

Thus $3$ remains prime in $\mathbb{Z}[i]$, while $5=(2+i)(2-i)$ splits. The example `Gauss(3,2)` is prime because its norm is 13. The norm criterion “the norm is rational prime” is sufficient but, for a real rational integer embedded in $\mathbb{Z}[i]$, the inert case needs the first clause above; norm alone does not detect every Gaussian prime.

Useful methods include `norm`/`iabs`, `abs`, `conj`, `inv`, `gcd`, `gcd_norm`, `factor`, `factor_exp`, `divisors`, `is_prime`, `is_coprime`, `is_div`, `powmod`, and `invmod`. The quotient $a/b$ may have rational real and imaginary parts; it need not remain in $\mathbb{Z}[i]$.

### 14.2 `Quadratic`: a quadratic ring model

`Quadratic(a,b,p,q)` represents

$$
\alpha=a+bt,\qquad t^2=p+qt,
$$

so $t$ satisfies $t^2-qt-p=0$. The parameters $p,q$ determine the ring; arithmetic operations on elements must use the same pair $(p,q)$.

```ruby
var alpha = Quadratic(3, 4, 1, 1)  # 3 + 4*t, t^2 = t + 1
say alpha**2
say alpha.norm
say alpha.trace
say alpha.conj
say alpha.discriminant
```

The algebraic formulas are

$$
\begin{aligned}
\overline{a+bt}&=(a+bq)-bt,\\
N(a+bt)&=a^2+abq-b^2p,\\
\mathrm{Tr}(a+bt)&=2a+bq,\\
\Delta&=q^2+4p.
\end{aligned}
$$

The discriminant $q^2+4p$ is that of the defining monic quadratic polynomial. `roots` returns both roots of the defining polynomial; `to_n` evaluates at the principal root. `is_real_embedding` checks whether that root is real.

### 14.3 Choosing the integral basis of a quadratic field

Let $d$ be squarefree and $K=\mathbb{Q}(\sqrt{d})$. Its ring of integers is

$$
\mathcal O_K=\begin{cases}
\mathbb Z[\sqrt d],&d\equiv2,3\pmod4,\\
\mathbb Z[(1+\sqrt d)/2],&d\equiv1\pmod4.
\end{cases}
$$

The `Quadratic` parameters should match that integral generator if the computation is intended to take place in $\mathcal{O}_K$.

For $d\equiv 2,3 \pmod 4$, use $t=\sqrt{d}$, so $t^2=d$:

```ruby
var sqrt2 = Quadratic(0, 1, 2, 0)
```

For $d\equiv 1 \pmod 4$, use $t=(1+\sqrt{d})/2$, which satisfies $t^2=t+(d-1)/4$:

```ruby
# O_Q(sqrt(5)) = Z[(1+sqrt(5))/2]
var phi = Quadratic(0, 1, 1, 1)
```

For general $p,q$, the class represents the ring defined by the relation; it does not infer or certify that the ring is the maximal order. Its discriminant is the polynomial discriminant $q^2+4p$. To study a particular number field rigorously, first identify its fundamental discriminant and integral basis, then select matching $p,q$.

### 14.4 Norms, units, gcds, and associates

The norm is multiplicative and maps a quadratic element to an ordinary `Number`. When the ring is the full ring of integers and the norm is being used to test units, $|N(\alpha)|=1$ is equivalent to $\alpha$ being a unit. Sidef exposes `norm`, `trace`, `conj`, `inv`, `is_unit`, `is_associate`, `gcd`, `lcm`, and `is_coprime`.

```ruby
var t = Quadratic(0, 1, 1, 1)
say t.norm             # -1
say t.is_unit          # true
say (t * t.conj)       #  -1, represented in the same ring
```

The Euclidean `divmod` chooses a quotient by rounding to a nearby element so as to minimize the norm of the remainder. `gcd` then uses repeated remainders. This is appropriate for norm-Euclidean rings, but a general quadratic integer ring need not be norm-Euclidean. For a non-Euclidean ring, do not interpret a computed gcd as a general ideal-theoretic gcd without checking the ring's arithmetic properties.

`Quadratic.is_prime` is deliberately conservative: it returns true when the absolute norm is a rational prime. The POD explicitly says this condition is sufficient but not necessary for irreducibility in the ring. A false result does not prove that the element is reducible.

### 14.5 Pell equations and units

For $d>0$, a solution to $x^2-dy^2=\pm 1$ is a unit $x+y\sqrt{d}$ in the quadratic order. Once a fundamental unit is known, powers generate the unit group up to sign in the real quadratic field. For $d=2$, the unit $1+\sqrt{2}$ has norm $-1$; its square $3+2\sqrt{2}$ has norm $+1$:

```ruby
var u = Quadratic(1, 1, 2, 0)  # 1 + sqrt(2)
say u.norm                     # -1
say (u**2).norm                # 1
say u**10
```

Use `solve_pell(d,N)` when the goal is to solve a norm equation. Use `Quadratic` powers when the unit or recurrence is already known and many terms are needed. Do not infer the complete unit group for an arbitrary field just from one solution returned by an unrelated search.

### 14.6 Splitting of rational primes

For a quadratic field with fundamental discriminant $D$, an unramified rational prime $p$ splits or remains inert according to the Kronecker symbol:

$$
\left(\frac Dp\right)=
\begin{cases}
+1,&p\text{ splits},\\
-1,&p\text{ is inert},
\end{cases}
$$

and primes dividing $D$ ramify. In Sidef:

```ruby
var D = coredisc(5)
say kronecker(D, 11)       # splitting character at 11
```

For $\mathbb{Q}(i)$, the familiar rule is: $2$ ramifies, primes $p\equiv 1 \pmod 4$ split, and primes $p\equiv 3 \pmod 4$ remain inert. The splitting of $p$ can also be studied by factoring the minimal polynomial of an integral generator modulo $p$; repeated roots correspond to ramification when the prime divides the discriminant.

A useful computational workflow is:

1. compute the fundamental discriminant (e.g. `coredisc(d)`);
2. evaluate `kronecker(D,p)` for unramified primes;
3. solve the corresponding polynomial congruence modulo $p$ when explicit residue roots are needed;
4. verify the norm or factorization in the chosen ring.

### 14.7 Eisenstein integers and cyclotomic examples

The Eisenstein integers use $\omega=(-1+\sqrt{-3})/2$, satisfying $\omega^2+\omega+1=0$. In Sidef this is `Quadratic(0,1,-1,-1)`:

```ruby
var w = Quadratic(0, 1, -1, -1)
say (w**2 + w + 1)       # 0
say w.norm               # 1
```

This ring is the ring of integers of $\mathbb{Q}(\sqrt{-3})$ and has six units. It is the natural setting for norms of the form $a^2-ab+b^2$ and for the factorization behavior of primes in the Eisenstein integers.

Cyclotomic polynomials are available through `cyclotomic(n)` and `cyclotomicmod(n,m)`. A primitive $n$-th root of unity satisfies $\Phi_n(\zeta_n)=0$; consequently, $\mathbb{Q}[x]/(\Phi_n(x))$ gives a standard quotient representation of the cyclotomic field $\mathbb{Q}(\zeta_n)$. For example, $\Phi_3(x)=x^2+x+1$ produces the Eisenstein relation, while $\Phi_4(x)=x^2+1$ produces $\mathbb{Q}(i)$.

```ruby
say cyclotomic(3)
say cyclotomic(8)

var zeta3 = PolynomialMod([1, 0], cyclotomic(3))
say (zeta3**2 + zeta3 + 1)
```

A quotient by a cyclotomic polynomial represents the field as a polynomial residue algebra. It does not by itself compute the full ring-of-integers arithmetic or ideal theory for a general cyclotomic field.

---

## 15. Quaternions and norm identities

`Quaternion(a,b,c,d)` represents $a+bi+cj+dk$, with the Hamilton relations

$$
i^2=j^2=k^2=ijk=-1,
\qquad ij=k=-ji.
$$

Multiplication is **not commutative**:

```ruby
var a = Quaternion(1, 2, 3, 4)
var b = Quaternion(5, 6, 7, 8)
say (a*b)
say (b*a)             # generally different

say a.norm
say a.conj
say (a*a.conj)
```

The norm is $a^2+b^2+c^2+d^2$ (the squared magnitude), conjugation negates the three imaginary coefficients, and the norm is multiplicative:

$$
N(q_1q_2)=N(q_1)N(q_2).
$$

This identity gives Euler's four-square composition law: the product of two integers represented as sums of four squares is again a sum of four squares. Sidef's quaternion type is useful for constructing and verifying these identities. The class also supplies arithmetic, powers, component access (`a`, `b`, `c`, `d`, `parts`, `reals`), `abs`, `norm`, `conj`, `inv`, `sgn`, `powmod`, `invmod`, and coprimality helpers.

Do not reorder quaternion factors in an algorithm unless commutativity has been proved for the particular inputs. Also distinguish the quaternion norm from the absolute value: `norm` is the sum of four squares, while `abs` is its square root.

---

## 16. Analytic number theory and special functions

Sidef combines exact arithmetic with MPFR-backed real computation. This is useful for numerical exploration of analytic questions, but it is important to keep the numerical and exact parts of a proof separate. Increase `Num!PREC` before evaluating constants, logarithms, or special functions; do not expect a high-precision approximation to constitute a rigorous error bound unless the algorithm explicitly supplies one.

### 16.1 Constants and elementary analytic functions

The mathematical constants are available as `Num` class values:

```ruby
say Num.pi                 # π
say Num.e                  # e
say Num.gamma              # Euler–Mascheroni constant γ
say Num.CatalanG           # Catalan's constant G
say Num.zero
say Num.one
say Num.mone
say Num.inf
say Num.nan
```

The global functions and corresponding numeric methods include `exp`, `exp2`, `exp10`, `log`, `ln`, `log2`, `log10`, `sqrt`, `cbrt`, and the ordinary trigonometric and hyperbolic functions. Inverse functions include `asin`, `acos`, `atan`, `atan2`, `asinh`, `acosh`, and `atanh`; reciprocal families include `sec`, `csc`, `cot` and their hyperbolic analogues. `deg2rad` and `rad2deg` convert angular units.

```ruby
local Num!PREC = 256

say log(100, 10)
say exp(1)
say (Num.pi / 4).sin
say 90.deg2rad
say 1.rad2deg
```

Use `atan2(y,x)` rather than `atan(y/x)` when the quadrant matters. Functions such as logarithms and square roots have domain restrictions over the reals; use complex values when the intended branch and domain require them.

### 16.2 Gamma, beta, and related functions

The current `Number` API includes:

- `gamma(x)` and `lgamma(x)` / `lngamma(x)` for the gamma function and its logarithm;
- `digamma(x)` for the logarithmic derivative of gamma;
- `beta(x,y)` for the beta function;
- `harm(n)` and `harmreal(x)` for harmonic-number and real-argument variants;
- `agm(x,y)` for the arithmetic–geometric mean;
- `lambert_w(x)` for the Lambert W function;
- `erf(x)` and `erfc(x)` for the error function and its complement;
- `ei(x)` for the exponential integral;
- `ai(x)` for the Airy Ai function;
- `bessel_j(n,x)` and `bessel_y(n,x)` for Bessel functions of the first and second kinds.

For example, the identity

$$
B(x,y)=\frac{\Gamma(x)\Gamma(y)}{\Gamma(x+y)}
$$

can be checked numerically at elevated precision:

```ruby
local Num!PREC = 256
var x = 3/7
var y = 5/9
say beta(x, y)
say gamma(x) * gamma(y) / gamma(x+y)
```

The result of `gamma` at a pole, or of a special function outside its real domain, needs the same care as in any numerical library. Check the POD for supported argument types and branch conventions.

### 16.3 Zeta, eta, logarithmic integrals, and prime-counting approximations

The special-function API includes `zeta`, `eta`, `li`, `li2`, `lnbern`, and `expint`-related functionality (`ei`). In the current `Number` POD, `zeta(s)` is documented for **real** arguments. Do not silently interpret it as a general complex analytic continuation.

```ruby
local Num!PREC = 256

say zeta(2)                  # π²/6
say eta(2)                   # (1 - 2^(1-2))*ζ(2)
say li(1000)
```

The logarithmic integral `li(x)` is useful when comparing the prime-counting function with its classical analytic approximation. Sidef's exact/combinatorial prime counter and its analytic approximation answer different computational questions:

```ruby
var n = 10**6
say primepi(n)               # exact count π(n)
say li(n)                    # analytic approximation
say (primepi(n) - li(n))     # discrepancy, evaluated numerically
```

Here `primepi(n)` is the prime-counting function, whereas `Num.pi` is the circular constant. Do not confuse `pi(n)` with `Num.pi`.

The von Mangoldt function and its summatory function are available as `mangoldt(n)` and `exp_mangoldt(n)` / `exp_mangoldt_sum(n)` in Sidef's naming scheme; `mertens(n)` is the Mertens summatory function for Möbius values. `liouville(n)` and `liouville_sum(n)` provide the Liouville function and its summatory counterpart. These are useful for experiments with explicit formulae and cancellation, while the precision and complexity of the requested range still matter.

### 16.4 Class numbers, Cohen's $H(r,n)$, and elliptic-curve point counts

Three useful arithmetic interfaces are:

```ruby
say hclassno(23)       # Hurwitz–Kronecker class number
say cohen_h(2, 4)      # Cohen's H(r, n); cohen_h(1, n) == hclassno(n)
say ellcard(1, 1, 101) # number of points on y² = x³ + x + 1 over F_101
```

`hclassno(n)` computes the Hurwitz–Kronecker class number according to the conventions in its POD entry; it should not be casually identified with the ordinary class number of every quadratic order without checking the normalization and discriminant convention. Added in Sidef 26.12, `cohen_h(r,n)` generalizes `hclassno(n)` (with `cohen_h(1, n) == hclassno(n)` and $H(r,0) = \zeta(1-2r) = -B_{2r}/(2r)$) and supports a sublinear $O(\sqrt{\mathrm{rad}(n)})$ PARI/GP path when `Num!USE_PARI_GP = true`. `ellcard(A,B,p)` counts points on the short Weierstrass curve $y^2 = x^3 + Ax + B$ over the finite field of prime order $p$; ensure the curve is nonsingular and the arguments satisfy the documented assumptions.

### 16.5 Numerical versus exact work

For research code, make the boundary explicit:

- Keep integer, rational, modular, and polynomial identities exact whenever possible.
- Use `Num!PREC` to control floating-point precision, not to change exact integer arithmetic.
- For a numerical root or special-function value, record the precision and the method's limitations.
- If a numerical result suggests an integer identity, recover a candidate exactly and verify it using integer arithmetic.

---

## 17. Combinatorics, partitions, and discrete structures

Sidef includes a broad collection of combinatorial counting functions as well as routines that enumerate the underlying objects. The distinction matters: a count can be feasible when constructing every object is not.

### 17.1 Factorials and generalized factorials

```ruby
say 20!
say 15!!
say factorial(100)
say double_factorial(21)
say falling_factorial(12, 4)
say rising_factorial(12, 4)
say hyperfactorial(10)
say superfactorial(10)
```

The API also includes `factorial_sum`, `factorialmod`, `factorial_valuation`, `mfac`, `lnsuperfactorial`, and `hyperfactorial_ln`. Use modular or logarithmic variants when the full integer is much larger than the quantity actually needed.

### 17.2 Binomial coefficients and permutations

```ruby
say binomial(100, 40)
say binomialmod(100, 40, 101)
say multinomial(3, 2, 1)
say subfactorial(10)          # derangements
say stirling(10, 4)
say stirling2(10, 4)
```

The combinatorial toolkit includes `binomial`, `binomialmod`, `multinomial`, `stirling`, `stirling2`, `stirling3`, `eulerian`, `derangements`, `subfactorial`, and `fubini` / `fubini_numbers`.

Enumeration methods include `permutations`, `combinations`, `combinations_with_repetition`, `subsets`, `multisets`, `tuples`, `tuples_with_repetition`, `circular_permutations`, `necklaces`, and `necklaces_aperiodic`. These typically return or generate many objects; estimate the output size before enumerating.

### 17.3 Integer partitions

For partitions of an integer, Sidef provides `partition_count`, `partitions`, and `strict_partitions`. In Sidef 26.12, `partitions` and `strict_partitions` accept an optional second array argument restricting the allowed parts. The prime-partition routines are `prime_partitions` and `strict_prime_partitions`.

```ruby
say partition_count(50)
say partitions(8)
say strict_partitions(8)
say partitions(42, [5, 7, 13])
say strict_partitions(42, [3, 4, 6, 7, 9, 11, 13])
say prime_partitions(20)
say strict_prime_partitions(20)
```

Use the count-only interface when only the number of partitions is needed. Materializing all partitions can become infeasible rapidly.

Other related routines include `multiplicative_partitions(n)`, which concerns factorizations into factors rather than additive partitions, and `farey(n)` / `farey_neighbors(a,b,n)` for Farey sequences and neighbor computations.

### 17.4 Frobenius and additive representation problems

`frobenius_number(a,b,...)` computes the Frobenius number for a set of positive generators under its documented coprimality assumptions. For two coprime positive integers this has the closed form $ab-a-b$; for larger sets the computation is more substantial.

Sidef also provides representation functions such as `sum_of_squares`, `squares_r`, `sum_of_cubes`, `sum_of_polygonals`, and `primitive_pythagorean_triples`. See [Section 12](#12-continued-fractions-and-diophantine-equations) for quadratic-form solvers.

---

## 18. Randomness, experiments, and performance

### 18.1 Random values and primes

The random-number API includes:

```ruby
say rand                 # floating-point random value
say irand(100)           # integer in the documented range
say random_prime(10**6)  # random prime under the supplied bound
say random_nbit_prime(256)
say random_nbit_safe_prime(256)
say random_nbit_strong_prime(256)
say random_maurer_nbit_prime(256)
say random_ndigit_prime(50)
say random_bytes(32)
```

Other interfaces include `urand`, `seed`, `useed`, `random_string`, and `miller_rabin_random`. Consult the POD for inclusive/exclusive endpoint conventions and for the security properties of the underlying generator. A general-purpose pseudorandom generator is not automatically suitable for cryptographic key generation. For reproducible experiments, set and record the seed using the supported `seed` interface; do not reuse a fixed seed in production cryptography.

### 18.2 Configuration switches and optional backends

The principal controls are class variables on `Num`:

| Setting | Purpose |
|---|---|
| `Num!PREC` | MPFR precision in bits |
| `Num!ROUND` | MPFR rounding mode |
| `Num!VERBOSE` | Diagnostic output from selected routines |
| `Num!USE_YAFU` | Use YAFU for very large integer factorizations (latest `Math::Prime::Util::GMP::factor()` is faster) |
| `Num!USE_PFGW` | Allow PFGW64 as a primality pretest |
| `Num!USE_PARI_GP` | Use PARI/GP in methods with an implemented backend (e.g. `cohen_h`, `squares_r`) |
| `Num!USE_FACTORDB` | Allow FactorDB lookups where supported |
| `Num!USE_PRIMECOUNT` | Use the external `primecount` program where supported |
| `Num!USE_PRIMESUM` | Use the external `primesum` program where supported |
| `Num!USE_CONJECTURES` | Enable methods explicitly marked as conjectural/conditional |
| `Num!SPECIAL_FACTORS` | Try recognized algebraic forms during factorization |

These are opt-in switches, not universal accelerators. They only affect methods that consult them, and they may introduce external dependencies, nondeterminism, or different trust assumptions. In Sidef 26.12, PARI/GP support is used for selected expensive tasks such as `cohen_h(r,n)` and `squares_r(n,k)`, while general integer factorization uses `Math::Prime::Util::GMP::factor()` instead of PARI/GP or YAFU.

A scoped setting is preferable in a library function:

```ruby
func high_precision_calculation {
    local Num!PREC = 1024
    return zeta(3)
}
```

For a reproducible computational experiment, record at least the Sidef release, relevant `Num` settings, external program/library versions, input bounds, and whether the answer was proven, probable, or numerical.

### 18.3 Choosing the right algorithm

A few practical principles:

- Use `factor_exp` if the exponents are needed; it avoids reconstructing them from a repeated-factor list.
- Use `primepi` or `primes_sum` instead of generating every prime when only a count or sum is needed.
- Prefer `*_each` iterators when streaming output avoids holding a large array in memory.
- Use `isqrt`, `iroot`, `ilog`, and modular prefilters to avoid floating-point boundary errors in integer searches.
- Use `expmod`/`powmod` rather than forming an enormous power and reducing afterward.
- Use `factorialmod`, `binomialmod`, `fibmod`, `lucasUmod`, and related modular sequence routines when only a residue is required.
- Apply cheap congruence, valuation, and size constraints before expensive primality or factorization tests.
- Benchmark on the actual input distribution. A theoretically stronger pruning test can be slower than the work it saves.

### 18.4 Sieve-based experiments

For a moderate upper bound, a sieve is usually preferable to testing each integer independently. The following is a simple Eratosthenes-style example written in Sidef; it illustrates the data flow rather than replacing the optimized prime iterators built into Sidef:

```ruby
func prime_sieve(limit) {
    return [] if (limit < 2)

    var composite = [false] * (limit + 1)
    for (p in (2..isqrt(limit))) {
        next if (composite[p])
        for (m in range(p*p, limit, p)) {
            composite[m] = true
        }
    }

    return (2..limit).grep {|n| !composite[n] }
}

say prime_sieve(100)
```

For very large ranges, segmented sieving, wheel pre-sieving, or the built-in prime-generation facilities are usually more appropriate. The best choice depends on whether the program needs the actual primes, a prime count, or only a filtered subset.

---

## 19. Common pitfalls and verification strategy

### 19.1 Exact, probable, proved, and numerical answers are different

A primality predicate can be probabilistic, a factorization may contain unresolved composite cofactors, and a numerical approximation may be accurate without being a proof. Use the explicit interfaces (`is_prob_prime`, `is_prov_prime`, `is_bpsw_prime`, `is_ecpp_prime`, and the other documented tests) according to the standard of evidence required. When a result is intended for publication, record the proof status and verify any factorization by multiplying the factors back together.

### 19.2 Integer division and negative values

`//` is floor division, not truncation toward zero. For negative operands these differ:

```ruby
say (-17 // 5)          # -4: floor division
say idiv_trunc(-17, 5)  # -3: truncation toward zero
say idiv_ceil(-17, 5)   # -3: ceiling division
```

Choose the operation that matches the mathematical definition in the algorithm. This is particularly important in Euclidean algorithms, interval endpoints, and signed congruence calculations.

### 19.3 `pi` and `tau` are overloaded names

- `pi(n)` is the prime-counting function; `Num.pi` is $\pi$.
- `tau(n)` is the divisor-count function; `Num.tau` is $2\pi$.

Use the explicit `primepi(n)` and `sigma0(n)` names in documentation or code where ambiguity would be distracting.

### 19.4 Divisors are not all the same family

Do not substitute `udivisors`, `squarefree_divisors`, `powerfree_divisors`, `prime_power_divisors`, `unitary`-style methods, or `powerful_divisors` for ordinary divisors. Their associated sigma functions sum over different sets. The prefixes in these method names encode the family; consult the POD entry for exact membership conditions.

### 19.5 A quadratic element is not automatically an algebraic integer in the maximal order

`Quadratic(a,b,p,q)` models the order generated by a root of $t^2-qt-p$. It does not silently change basis to the maximal ring of integers. In a quadratic field $\mathbb{Q}(\sqrt{d})$ with squarefree $d$, the familiar integral basis is $1,\sqrt{d}$ for $d \equiv 2,3 \pmod 4$ and $1,(1+\sqrt{d})/2$ for $d \equiv 1 \pmod 4$. Choose the generator accordingly before interpreting divisibility or factorization as statements in the full ring of integers.

### 19.6 Norm primality is only a sufficient element-primality test

In the `Quadratic` POD, `is_prime` is based on the absolute norm being a rational prime. This is sufficient for irreducibility, but it is not a complete characterization of prime elements in every quadratic order. The same kind of caveat applies when transferring rational primality intuition to Gaussian or other algebraic integer rings.

### 19.7 Numerical polynomial roots are not exact factorization

`Polynomial.roots` is a numerical root routine; repeated roots and ill-conditioned polynomials require care. For roots modulo an integer use `roots_mod`, `rootmod`, `rootmod_all`, or the appropriate modular solver. For exact symbolic factorization, use exact coefficient arithmetic and verify the resulting identity.

### 19.8 A bounded Diophantine search is not a complete solver

`solve_thue(D,k,N,bound,...)` searches the documented bounded range of $y$; an empty result only excludes solutions within that bound. Do not state that the general Thue equation has no solution based solely on a bounded search.

### 19.9 Validate every computed identity independently

A robust research script should check its outputs:

```ruby
var n = 2**128 - 1
var f = n.factor
say (f.prod == n)
say f.all {|p| p.is_prov_prime }

var x = Mod(7, 101)
say (x**100 == Mod(1, 101))

var p = Polynomial([1, 0, -1])
var q = Polynomial([1, -1])
say (p == q * (Polynomial([1, 1])))
```

Where an API returns multiple roots or representations, verify each candidate by substitution and check whether the documented output promises all solutions or only one representative.

---

## 20. Mathematical API index

This section is an index, not a substitute for the individual POD signatures. It groups the principal mathematical routines in the Sidef 26.12 `Number` API and the related numeric classes. Methods often have standalone-function and method-call forms; aliases and overloads are documented in the relevant POD entry. A method appearing here does not imply that every argument type is accepted or that all variants share the same signature.

### 20.1 Integer arithmetic, representation, conversion, and searching

| Area | Main interfaces |
|---|---|
| Arithmetic | `add`, `sub`, `mul`, `div`, `idiv`, `mod`, `smod`, `pow`, `neg`, `sgn`, `abs`, `inv`, `sqr`, `cube`, `factorial`, `double_factorial`, `sum`, `prod`, `min`, `max`, `hypot`, `geometric_sum`, `divides`, `is_divisible` |
| Integer-specialized arithmetic | `iabs`, `iadd`, `icmp`, `imod`, `imul`, `ineg`, `isub` |
| Exact and approximate comparisons | `<=>`, `acmp`, `approx_ge`, `approx_gt`, `approx_le`, `approx_lt`, `approx_ne`, `=~=`, `<~>` |
| Division modes | `idiv_ceil`, `idiv_round`, `idiv_trunc`, `divmod`, `polymod` |
| Exact roots and powers | `isqrt`, `isqrtrem`, `icbrt`, `iroot`, `irootrem`, `ipow`, `ipow2`, `ipow10`, `tetration`, `tetrationmod`, `perfect_root`, `sqrtQ`, `sqrt_cfrac`, `sqrt_cfrac_period`, `sqrt_cfrac_period_each`, `sqrt_cfrac_period_len` |
| Integer logarithms | `ilog`, `ilog2`, `ilog10`, `lgrt` |
| Real logarithms/exponentials | `exp`, `exp2`, `exp10`, `expnorm`, `log`, `ln`, `ln2` (constant `Num.ln2`), `log2`, `log10`, `sqrt`, `cbrt`, `root` |
| Rounding | `floor`, `ceil`, `round`/`roundf`, `idiv_ceil`, `idiv_round`, `idiv_trunc` |
| Bases and digits | `Number`, `base`, `in_base`, `as_bin`, `as_dec`, `as_hex`, `as_oct`, `as_frac`, `as_rat`, `as_int`, `digits`, `digits2num`, `digit`, `digits_sum`, `digital_root`, `flip`, `len`, `commify`, `rotate`, `egypt_greedy`, `cfrac`, `convergents`, `lift`, `nude`, `nu`, `de`, `rat`, `rat_approx`, `to_n`, `to_f`, `to_poly`, `to_s` |
| Bits | `getbit`/`bit`, `setbit`, `clearbit`, `flipbit`, `bits`, `lsb`, `msb`, `bit_scan0`, `bit_scan1`, `popcount`, `hamdist` |
| Iteration and ranges | `of`, `by`, `times`, `range`, `downto`, `run`, `defs`, `st`, `nd`, `rd`, `th`, `Math.seq` |
| Searching | `bsearch`, `bsearch_ge`, `bsearch_le`, `bsearch_min`, `bsearch_max`, `bsearch_solve` |
| Numeric classification | `is_int`, `is_rat`, `is_float`, `is_complex`, `is_real`, `is_imag`, `is_zero`, `is_one`, `is_mone`, `is_pos`, `is_neg`, `is_inf`, `is_ninf`, `is_nan` |
| Means | `arithmetic_mean`, `geometric_mean`, `harmonic_mean`, `median`, `avg`, `variance`, `stddev` |

### 20.2 Primes, primality, and prime families

| Area | Main interfaces |
|---|---|
| Prime generation | `prime`, `primes`, `primes_each`, `next_prime`, `next_primes`, `prev_prime`, `prev_primes`, `twin_primes`, `next_twin_prime`, `prime_cluster`, `pn_primes`, `all_prime` |
| Prime counting/sums | `primepi`, `primepi_lower`, `primepi_upper`, `primes_sum`, `prime_lower`, `prime_upper`, `prime_power_count`, `prime_power_count_lower`, `prime_power_count_upper`, `prime_power_sum`, `prime_power_lower`, `prime_power_upper` |
| General primality | `is_prime`, `is_prob_prime`, `is_prov_prime`, `is_bpsw_prime`, `primality_pretest`, `is_aks_prime`, `is_ecpp_prime` |
| Specialized primality | `is_nm1_prime`, `is_np1_prime`, `is_llr_prime`, `is_proth_prime`, `is_mersenne_prime`, `is_safe_prime`, `is_sophie_germain`, `is_twin_prime`, `is_balanced_prime`, `is_sexy_prime`, `is_emirp`, `is_gaussian_prime` |
| Fermat/Lucas/Frobenius tests | `is_psp`, `is_strong_psp`, `is_euler_psp`, `is_abs_euler_psp`, `is_bfsw_psp`, `is_lucas_psp`, `is_strong_lucas_psp`, `is_stronger_lucas_psp`, `is_strongish_lucas_psp`, `is_lucasv_psp`, `is_strong_fib`, `is_frobenius_psp`, `is_fib_psp`, `is_pell_psp`, `is_pell_lucas_psp`, `is_perrin_psp`, `is_vpsp`, `is_over_psp`, `is_super_psp`, `is_plumb_psp`, `is_khashin_psp`, `is_underwood_psp`, `strong_fermat_psp` |
| Pseudoprime generators | `fermat_psp`, `fermat_psp_each`, `squarefree_fermat_psp`, `squarefree_fermat_psp_each`, `squarefree_strong_fermat_psp`, `squarefree_strong_fermat_psp_each`, `strong_fermat_psp_each` |
| Composite prime-like families | `is_carmichael`, `carmichael`, `carmichael_each`, `carmichael_strong_fermat`, `carmichael_strong_fermat_each`, `is_lucas_carmichael`, `lucas_carmichael`, `lucas_carmichael_each`, `is_imprimitive_carmichael` |
| Almost-primes | `is_almost_prime`, `almost_primes`, `almost_primes_each`, `almost_prime_count`, `almost_prime_sum`, `almost_prime_divisors`, `next_almost_prime`, `prev_almost_prime`, `nth_almost_prime`, `squarefree_almost_primes`, `squarefree_almost_primes_each`, `squarefree_almost_prime_count`, `squarefree_almost_prime_sum`, `next_squarefree_almost_prime`, `prev_squarefree_almost_prime`, `nth_squarefree_almost_prime` |
| Fixed-$\Omega$ primes | `is_omega_prime`, `omega_primes`, `omega_primes_each`, `omega_prime_count`, `omega_prime_sum`, `omega_prime_divisors`, `next_omega_prime`, `prev_omega_prime`, `nth_omega_prime` |
| Other structured factors | `is_semiprime`, `semiprimes`, `semiprimes_each`, `semiprime`, `semiprime_count`, `semiprime_sum`, `next_semiprime`, `prev_semiprime`, `squarefree_semiprimes`, `squarefree_semiprimes_each`, `squarefree_semiprime_count`, `squarefree_semiprime_sum`, `next_squarefree_semiprime`, `prev_squarefree_semiprime`, `is_prime_power`, `prime_powers`, `prime_powers_each`, `prime_power`, `prime_power_count`, `prime_power_sum`, `next_prime_power`, `prev_prime_power`, `nth_prime_power`, `sphenic`, `sphenic_each`, `sphenic_count`, `next_sphenic`, `prev_sphenic`, `nth_sphenic` |
| Primorials and forms | `pn_primorial`, `lnsuperprimorial`, `linear_forms_primes` (aliases: `linear_forms`, `sieve_linear_forms`), `linear_forms_first` (aliases: `linear_forms_primes_first`, `sieve_linear_forms_first`), `prime_root` |

### 20.3 Factorization and divisor arithmetic

| Area | Main interfaces |
|---|---|
| Factorization and factorization maps | `factor`, `factor_exp`, `factor_map`, `factor_prod`, `factor_sum`, `factor_upto`, `prime_divisors`, `prime_signature`, `prime_signature_inverse`, `prime_signature_inverse_len` |
| GCD, LCM, and prime factors | `gcd`, `gcdext`, `lcm`, `is_coprime`, `gcd_factors`, `gcud`, `consecutive_lcm`, `lpf`, `gpf`, `lpf_sum`, `gpf_sum`, `valuation`, `remdiv` |
| Factor algorithms | `trial_factor`, `fermat_factor`, `rho_factor`, `rho_brent_factor`, `pm1_factor`, `pp1_factor`, `ecm_factor`, `qs_factor`, `squfof_factor`, `holf_factor`, `miller_factor`, `flt_factor`, `lucas_factor`, `fibonacci_factor`, `pell_factor`, `cyclotomic_factor`, `chebyshev_factor`, `cop_factor`, `dop_factor`, `germain_factor`, `mbe_factor`, `phi_finder_factor`, `special_factor` |
| Ordinary divisors | `divisors`, `divisors_each`, `divisors_map`, `divisors_sum`, `divisors_prod`, `proper_divisors`, `proper_sigma0`, `sigma`, `sigma0`, `tau`, `aliquot`, `abundancy`, `sum_remainders` |
| Unitary/binary families | `udivisors`, `usigma`, `usigma0`, `usigma_sum`, `usigma0_sum`, `usigma_inverse`, `bdivisors`, `bsigma`, `bsigma0`, `nbdivisors`, `nbsigma`, `nbsigma0` |
| Exponential divisors | `edivisors`, `esigma`, `esigma0`, `nedivisors`, `nesigma`, `nesigma0` |
| Infinitary divisors | `idivisors`, `isigma`, `isigma0`, `nidivisors`, `nisigma`, `nisigma0`, `inverse_count` |
| Square-related divisors | `square_divisors`, `square_sigma`, `square_sigma0`, `square_udivisors`, `square_usigma`, `square_usigma0`, `squarefree_divisors`, `squarefree_sigma`, `squarefree_udivisors`, `squarefree_usigma`, `squarefree_usigma0` |
| Powerful/power-free families | `powerful_divisors`, `powerful_sigma`, `powerful_sigma0`, `powerful_udivisors`, `powerful_usigma`, `powerful_usigma0`, `powerfree_divisors`, `powerfree_sigma`, `powerfree_sigma0`, `powerfree_udivisors`, `powerfree_usigma`, `powerfree_usigma0`, `squarefull_divisors` |
| Prime-power families | `prime_power_divisors`, `prime_power_sigma`, `prime_power_sigma0`, `prime_power_udivisors`, `prime_power_usigma`, `prime_power_usigma0`, `prime_udivisors`, `prime_usigma`, `prime_usigma0`, `prime_sigma`, `prime_sigma0`, `pp_divisors`, `pp_udivisors` |
| Other restricted divisors | `power_divisors`, `power_sigma`, `power_sigma0`, `power_udivisors`, `power_usigma`, `power_usigma0`, `nudivisors`, `nusigma`, `nusigma0`, `antidivisors`, `antidivisor_count`, `antidivisor_sum` |
| Inverse/summatory functions | `sigma_inverse`, `sigma_inverse_len`, `sigma_inverse_min`, `sigma_inverse_max`, `sigma_sum`, `sigma0_sum`, `tau_inverse`, `tau_inverse_len`, `piltz_tau` |

### 20.4 Multiplicative and additive arithmetic functions

`factor_prod` is the principal tool for defining a multiplicative function from its prime-power values. The built-in arithmetic-function interfaces include:

`omega`, `bigomega`, `rad`, `core`, `sopf`, `sopfr`, `valuation`, `moebius`, `moebius_range`, `moebius_inverse`, `mertens`, `liouville`, `liouville_sum`, `mangoldt`, `exp_mangoldt`, `exp_mangoldt_sum`, `totient`, `phi`, `totient_range`, `totient_sum`, `jordan_totient`, `schemmel_totient`, `bphi`, `iphi`, `iphi_sum`, `nuphi`, `nuphi_sum`, `uphi`, `uphi_sum`, `uphi_inverse`, `lambda`, `lambda_inverse`, `lambda_inverse_len`, `lambda_inverse_min`, `lambda_inverse_max`, `cototient`, `cototient_sum`, `psi`, `psi_sum`, `psi_inverse`, `psi_inverse_len`, `psi_inverse_min`, `psi_inverse_max`, `phi_inverse`, `phi_inverse_len`, `phi_inverse_min`, `phi_inverse_max`, `pillai`, `pillai_sum`, `ramanujan_sum`, `legendre_phi`, `make_coprime`, `derivative`, `logarithmic_derivative`, `dconv`, `dinv`, `dirichlet_sum`, `exp_omega`, `exp_omega_sum`, `exp_bigomega`, `exp_bigomega_sum`, `exp_squarefree_omega`, `exp_squarefree_omega_sum`, `bigomega_inverse`, `bigomega_inverse_len`, `bigomega_inverse_sum`, `bigomega_sum`, `omega_inverse`, `omega_inverse_len`, `omega_inverse_sum`, `uphi_inverse`, `omega_sum`, `sopf_sum`, and `sopfr_sum`.

The corresponding arithmetic predicates include `is_perfect`, `is_abundant`, `is_deficient`, `is_amicable`, `is_hyperperfect`, `is_pseudoperfect`, `is_weird`, `is_zumkeller`, `is_practical`, `is_primitive_abundant`, and `is_totient`.

### Special integer sets and structural predicates

The `Number` POD also groups a large collection of methods for generating, counting, classifying, and decomposing integer sets. The following inventory is useful when exploring these less commonly used families:

- **Composites:** `is_composite`, `is_odd_composite`, `composite`, `composites`, `composites_each`, `all_composite`, `composite_count`, `composite_count_lower`, `composite_count_upper`, `composite_lower`, `composite_upper`, `composite_sum`, `next_composite`, `next_composites`.
- **Squarefree and squarefull structure:** `is_squarefree`, `is_nonsquarefree`, `is_prob_squarefree`, `squarefree`, `squarefree_each`, `squarefree_count`, `squarefree_sum`, `next_squarefree`, `nth_squarefree`, `is_squarefull`, `squarefull`, `squarefull_each`, `squarefull_count`, `squarefull_sum`, `squarefull_part`, `next_squarefull`, `nth_squarefull`, `square_part`, `core`, `rad`.
- **Powerfree, powerful, cubefree, and cubefull sets:** `is_powerfree`, `is_nonpowerfree`, `powerfree`, `powerfree_each`, `powerfree_count`, `powerfree_sum`, `powerfree_part`, `powerfree_part_sum`, `powerfree_kernel`, `next_powerfree`, `nth_powerfree`; `is_powerful`, `powerful`, `powerful_each`, `powerful_count`, `powerful_sum`, `powerful_part`, `next_powerful`, `nth_powerful`; corresponding `is_cubefree`, `cubefree`, `cubefree_each`, `cubefree_count`, `cubefree_sum`, `cubefree_part`, `cubefree_kernel`, `next_cubefree`, `nth_cubefree`, `is_cubefull`, `cubefull`, `cubefull_each`, `cubefull_count`, `cubefull_sum`, `cubefull_part`, `next_cubefull`, `nth_cubefull`.
- **Smooth and rough numbers:** `is_smooth`, `is_rough`, `is_smooth_over_prod`, `smooth_numbers`, `smooth_count`, `smooth_divisors`, `smooth_part`, `rough_count`, `rough_divisors`, `rough_part`, `next_smooth`, `next_rough`, `nth_smooth`, `nth_rough`.
- **Perfect powers and integer shape:** `is_pow`, `is_power_of`, `perfect_power`, `perfect_power_count`, `perfect_power_sum`, `next_perfect_power`, `nth_perfect_power`, `next_pow`, `power_count`, `power_sum`, `power_part`, `cube_part`, `primitive_part`, `difference_of_squares`, `difference_of_cubes`.
- **Other classifications and transforms:** `is_even`, `is_odd`, `is_between`, `is_cyclic`, `is_fundamental`, `is_ntf`, `is_palindrome`, `is_pandigital`, `is_smith`, `is_square`, `is_cube`, `is_squarefree_almost_prime`, `is_squarefree_semiprime`, `is_nonpowerfree`, `nonpowerfree`, `nonpowerfree_each`, `nonpowerfree_count`, `nonpowerfree_sum`, `noncubefree`, `noncubefree_each`, `noncubefree_count`, `noncubefree_sum`, `nonsquarefree`, `nonsquarefree_each`, `nonsquarefree_count`, `nonsquarefree_sum`, `next_noncubefree`, `nth_noncubefree`, `next_nonpowerfree`, `nth_nonpowerfree`, `next_nonsquarefree`, `nth_nonsquarefree`, `fibonorial`, `primorial`, `pn_primorial`, `lnsuperprimorial`.

Many of these methods accept a restriction parameter (for example, a smoothness bound or a power exponent) and have generator, counting, summatory, predecessor/successor, or $n$-th-term variants. Consult the method-specific POD before relying on an assumed default or interpreting a bound as inclusive.

### 20.5 Modular arithmetic and residue theory

| Area | Main interfaces |
|---|---|
| Modular operations | `addmod`, `submod`, `mulmod`, `expmod`, `invmod`, `addmulmod`, `submulmod`, `muladdmod`, `muladdmulmod`, `mulsubmod`, `mulsubmulmod`, `geometric_summod`, `tetrationmod` |
| Congruences and CRT | `is_congruent`, `chinese`, `solve_lcg`, `solve_lcg_all`, `solve_quadratic_mod`, `solve_cubic_mod` |
| Residue symbols | `legendre`, `jacobi`, `kronecker`, `hilbert`, `qnr`, `coredisc`, `kronecker_delta` |
| Roots and orders | `rootmod`, `rootmod_all`, `sqrtmod`, `sqrtmod_all`, `znorder`, `znprimroot`, `is_primitive_root`, `znlog` |
| Quadratic forms | `reduce_quadratic_form`, `solve_quadratic_form`, `solve_binary_quadratic_form`, `solve_ternary_quadratic_form` |
| Other | `dedekind_sum`, `pisano_period` |

### 20.6 Recurrences, special sequences, and polynomials

The principal sequence interfaces include:

`fibonacci`, `fibonacci_inverse`, `fibmod`, `lucas`, `lucas_mod`, `lucasU`, `lucasUmod`, `lucasV`, `lucasvmod`, `lucasUVmod`, `pell`, `pell_lucas`, `solve_pell`, `jacobsthal`, `jacobsthal_lucas`, `padovan`, `padovanmod`, `perrin`, `perrinmod`, `tetranacci`, `tribonacci`, `collatz`, `catalan`, `motzkin`, `fusc`, `fibbinary`, `zeckendorf`, `polygonal`, `polygonal_inverse`, `polygonal_root`, `polygonal_root2`, `centered_polygonal`, `centered_polygonal_root`, `pyramidal`, `pyramidal_root`, `centered_pyramidal`, `centered_pyramidal_root`, `ipolygonal_root`, `ipolygonal_root2`, `is_centered_polygonal`, `is_chebyshev`, `is_fib`, `is_lucas`, `is_polygonal`, `is_polygonal2`, `is_pyramidal`, `isolve_quadratic`, `sum_of_polygonals`, `sum_of_squares`, `squares_r`, `sum_of_cubes`, and `primitive_pythagorean_triples`.

Polynomial and classical-number sequences include:

`bernoulli_numbers`, `bernoulli_polynomial`, `bern`, `bernreal`, `euler_numbers`, `euler_polynomial`, `euler`, `genocchi`, `secant_number`, `tangent_number`, `faulhaber`, `faulhaber_polynomial`, `faulhaber_range`, `solve_quadratic`, `solve_cubic`, `solve_quadraticQ`, `solve_thue`, `chebyshevT`, `chebyshevTmod`, `chebyshevU`, `chebyshevUmod`, `cyclotomic`, `cyclotomicmod`, `hermiteH`, `hermiteHe`, `laguerre`, `legendreP`, and `ramanujan_tau`.

### 20.7 Combinatorics

`factorial`, `double_factorial`, `factorial_sum`, `factorialmod`, `factorial_valuation`, `falling_factorial`, `rising_factorial`, `hyperfactorial`, `hyperfactorial_ln`, `superfactorial`, `lnsuperfactorial`, `mfac`, `binomial`, `binomialmod`, `multinomial`, `stirling`, `stirling2`, `stirling3`, `eulerian`, `bell`, `bellmod`, `fubini`, `fubini_numbers`, `derangements`, `subfactorial`, `partition_count`, `partitions`, `strict_partitions`, `prime_partitions`, `strict_prime_partitions`, `multiplicative_partitions`, `farey`, `farey_neighbors`, `frobenius_number`, `permutations`, `combinations`, `combinations_with_repetition`, `circular_permutations`, `subsets`, `multisets`, `tuples`, `tuples_with_repetition`, `necklaces`, and `necklaces_aperiodic`.

### 20.8 Analytic and statistical functions

`agm`, `ai`, `bessel_j`, `bessel_y`, `beta`, `cohen_h`, `digamma`, `gamma`, `lgamma`, `lngamma`, `erf`, `erfc`, `ei`, `eta`, `zeta`, `li`, `li2`, `lnbern`, `lambert_w`, `harm`, `harmreal`, `hclassno`, `ellcard`, `arithmetic_mean`, `geometric_mean`, `harmonic_mean`, `median`, `avg`, `variance`, and `stddev`.

Trigonometric/hyperbolic routines include `sin`, `cos`, `tan`, `cot`, `sec`, `csc`, `sinh`, `cosh`, `tanh`, `coth`, `sech`, `csch`, `asin`, `acos`, `atan`, `atan2`, `acot`, `asec`, `acsc`, `asinh`, `acosh`, `atanh`, `acoth`, `asech`, and `acsch`, together with `deg2rad`, `rad2deg`, and `sin_cos`.

### 20.9 Complex numbers and numeric predicates

The complex-number API includes `complex`, `i`, `re`, `im`, `arg`, `conj`, `norm`, `parts`, `reals`, `pair`, `cis`, `roots_of_unity`, `cadd`, `csub`, `cmul`, `cdiv`, `cinv`, `cmod`, `cpow`, `cpowmod`, `cinvmod`, `complex_cmp`, and `complex_ipow`.

### 20.10 Random generation

`rand`, `irand`, `urand`, `seed`, `useed`, `random_bytes`, `random_string`, `random_prime`, `random_nbit_prime`, `random_nbit_safe_prime`, `random_nbit_strong_prime`, `random_maurer_nbit_prime`, `random_ndigit_prime`, and `miller_rabin_random`.

### 20.11 Algebraic numeric classes

| Class | Important interfaces |
|---|---|
| `Mod` | arithmetic, `inv`, `sqrt`, `znorder`, `fib`, `lucas`, `lucasu`, `lucasv`, `chebyshevt`, `chebyshevu`, `cyclotomic`, `modulus`, `to_n`, `lift` |
| `Gauss` | arithmetic, `norm`, `abs`, `conj`, `inv`, `factor`, `factor_exp`, `divisors`, `gcd`, `gcd_norm`, `is_prime`, `is_unit`, `is_coprime`, `is_div`, `powmod`, `invmod`, `sgn`, `parts`, `reals` |
| `Quadratic` | arithmetic, `norm`, `trace`, `conj`, `inv`, `divmod`, `idiv`, `powmod`, `invmod`, `gcd`, `is_prime`, `is_unit`, `is_int`, `is_coprime`, `is_associate`, `roots`, `discriminant`, `is_real_embedding`, `floor`, `ceil`, `round`, `pretty`, `to_s` |
| `Polynomial` | arithmetic, `divmod`, `gcd`, `gcdext`, `lcm`, `invmod`, `powmod`, `degree`, `coeff`, `coefficients`, `exponents`, `content`, `primitive_part`, `normalize_to_monic`, `is_monic`, `is_squarefree`, `squarefree_part`, `derivative`, `eval`, `compose`, `roots`, `roots_mod`, `newton_method`, `from_roots` |
| `PolynomialMod` | quotient-ring and finite-field polynomial arithmetic, `divmod`, `gcd`, `gcdext`, `lcm`, `inv`, `pow`, `powmod`, `modulus`, `eval`, `derivative`, `chinese`, `to_poly`, `lift`, `factor`, `factor_exp`, `binomial`, `is_unit`, `is_zero`, `is_one` |
| `Quaternion` | noncommutative arithmetic, `norm`, `abs`, `conj`, `inv`, `sgn`, `powmod`, `invmod`, `parts`, `reals`, `a`, `b`, `c`, `d` |
| `Complex` | arbitrary-precision complex arithmetic, conjugation, components, absolute value, argument, and analytic functions |
| `Fraction` | `nu`, `de`, `nude`, `parts`, `as_mixed`, `reduce`, `mediant`, `to_n`, `lift`, `pretty`, `to_s` |

For `PolynomialMod`, the last constructor argument may be either a polynomial modulus (quotient-ring mode) or a scalar prime (coefficient arithmetic in $\mathrm{GF}(p)[x]$). Its `factor` and `factor_exp` routines specifically require the scalar-prime mode. The full class POD also documents inherited polynomial methods, coefficient-order conventions, and compatibility requirements when combining operands.

---

## 21. Further documentation and references

The Sidef beginner guide covers language syntax, blocks, objects, and program structure. This document assumes that material is already familiar. For API-level detail, method signatures, return values, aliases, and edge cases, the versioned POD is authoritative.

The following links target the Sidef 26.12 documentation on MetaCPAN:

- [Sidef release 26.12](https://metacpan.org/release/TRIZEN/Sidef-26.12)
- [Sidef::Types::Number::Number](https://metacpan.org/release/TRIZEN/Sidef-26.12/view/lib/Sidef/Types/Number/Number.pod)
- [Sidef::Types::Number::Mod](https://metacpan.org/release/TRIZEN/Sidef-26.12/view/lib/Sidef/Types/Number/Mod.pod)
- [Sidef::Types::Number::Fraction](https://metacpan.org/release/TRIZEN/Sidef-26.12/view/lib/Sidef/Types/Number/Fraction.pod)
- [Sidef::Types::Number::Complex](https://metacpan.org/release/TRIZEN/Sidef-26.12/view/lib/Sidef/Types/Number/Complex.pod)
- [Sidef::Types::Number::Gauss](https://metacpan.org/release/TRIZEN/Sidef-26.12/view/lib/Sidef/Types/Number/Gauss.pod)
- [Sidef::Types::Number::Quadratic](https://metacpan.org/release/TRIZEN/Sidef-26.12/view/lib/Sidef/Types/Number/Quadratic.pod)
- [Sidef::Types::Number::Quaternion](https://metacpan.org/release/TRIZEN/Sidef-26.12/view/lib/Sidef/Types/Number/Quaternion.pod)
- [Sidef::Types::Number::Polynomial](https://metacpan.org/release/TRIZEN/Sidef-26.12/view/lib/Sidef/Types/Number/Polynomial.pod)
- [Sidef::Types::Number::PolynomialMod](https://metacpan.org/release/TRIZEN/Sidef-26.12/view/lib/Sidef/Types/Number/PolynomialMod.pod)
- [Sidef Changes](https://metacpan.org/release/TRIZEN/Sidef-26.12/changes)
- [Sidef repository](https://github.com/trizen/sidef)

Sidef is an evolving language. For functions added after 26.12 or behavior that differs in a development checkout, compare the installed version's POD with the version linked above. This guide describes a research-oriented workflow and the mathematical meaning of the main interfaces; it is not a guarantee that every algorithm is suitable for every input size or every proof standard.

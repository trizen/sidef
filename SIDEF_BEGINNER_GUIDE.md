# Sidef Programming Language — Beginner's Guide

<div align="center">

**A modern, high-level programming language with beautiful syntax and powerful math**

[Try Online (no install needed)](https://tio.run/#sidef) • [Official Documentation](https://trizen.gitbook.io/sidef-lang/) • [GitHub](https://github.com/trizen/sidef)

</div>

---

## Table of Contents

1. [What is Sidef?](#1-what-is-sidef)
2. [Installation](#2-installation)
3. [Your First Program](#3-your-first-program)
4. [How to Run Sidef Code](#4-how-to-run-sidef-code)
5. [Comments](#5-comments)
6. [Variables](#6-variables)
7. [Numbers](#7-numbers)
8. [Strings](#8-strings)
9. [Booleans](#9-booleans)
10. [Operators and Expressions](#10-operators-and-expressions)
11. [Operator Precedence](#11-operator-precedence)
12. [Printing Output](#12-printing-output)
13. [Getting Input](#13-getting-input)
14. [Control Flow](#14-control-flow)
15. [Loops](#15-loops)
16. [Functions](#16-functions)
17. [Arrays](#17-arrays)
18. [Hashes (Dictionaries)](#18-hashes-dictionaries)
19. [String Operations](#19-string-operations)
20. [Working with Files](#20-working-with-files)
21. [Error Handling and Parser Messages](#21-error-handling-and-parser-messages)
22. [The REPL in Depth](#22-the-repl-in-depth)
23. [A Taste of Sidef's Math Powers](#23-a-taste-of-sidefs-math-powers)
24. [Beginner Projects to Try](#24-beginner-projects-to-try)
25. [Where to Learn More](#25-where-to-learn-more)

---

## 1. What is Sidef?

Sidef is a **modern, high-level programming language** that runs on top of Perl. It takes inspiration from several languages:

- **Ruby** — clean, readable syntax
- **Raku** — expressive features and metaoperators
- **Julia** — powerful mathematical capabilities

### Why learn Sidef?

- **Exact numbers by default.** Sidef stores decimals as exact fractions, so `0.1 + 0.2 == 0.3` is actually `true` — unlike most other languages.
- **Giant numbers, no effort.** It handles arbitrarily large integers and floats without any special libraries.
- **Rich built-in math.** Prime numbers, factorization, number theory — all built in.
- **Clean, readable syntax.** Code reads almost like plain English.
- **Functional and object-oriented.** You can mix styles naturally.

### A quick taste

```ruby
# Print the prime numbers <= 100
say 100.primes

# Exact decimal math (no floating-point surprises!)
say (0.1 + 0.2 == 0.3)    # true

# Factorial of 100 — a 158-digit number!
say 100!

# Sum all numbers from 1 to 100
say sum(1..100)
```

---

## 2. Installation

> 💡 **Want to try Sidef without installing anything?** Head to **[https://tio.run/#sidef](https://tio.run/#sidef)** and run code right in your browser.

Sidef requires three C math libraries: **GMP**, **MPFR**, and **MPC**. These provide big-number support. Your package manager handles them automatically with the commands below.

---

### Linux (Debian, Ubuntu, Linux Mint, and derivatives)

```bash
sudo apt install libgmp-dev libmpfr-dev libmpc-dev libc-dev cpanminus
cpanm --sudo -n Sidef
```

Then verify:
```bash
sidef -v
```

---

### Linux (Arch Linux / Manjaro)

```bash
trizen -S sidef
```

---

### macOS (with Homebrew)

```bash
brew install gmp mpfr libmpc
cpan Sidef
```

---

### Android (Termux)

```bash
pkg install perl make clang libgmp libmpfr libmpc
cpan -T Sidef
```

---

### Windows

Download the ready-to-run executable from the [GitHub Releases page](https://github.com/trizen/sidef/releases).

---

### Installing via CPAN (any platform)

If you have Perl installed, you can always install via CPAN:

```bash
cpan Sidef
```

Or skip the test suite for a faster install:

```bash
cpan -T Sidef
```

---

### Building from source

```bash
wget 'https://github.com/trizen/sidef/archive/master.zip' -O master.zip
unzip master.zip
cd sidef-master
perl Build.PL
sudo ./Build installdeps
sudo ./Build install
```

---

### Verify your installation

```bash
sidef -v    # Print version
sidef -h    # Print help
```

---

## 3. Your First Program

Create a file called `hello.sf` (Sidef files use the `.sf` extension):

```ruby
#!/usr/bin/sidef

say "Hello, World!"
```

The first line (`#!/usr/bin/sidef`) is called a **shebang** — it's optional, but it tells the operating system which program to use to run this file. You can leave it out if you want.

Save the file and run it (see the next section for how to do that). You should see:

```
Hello, World!
```

Congratulations — you just ran your first Sidef program! 🎉

---

## 4. How to Run Sidef Code

### Run a script file

```bash
sidef hello.sf
```

### Run code directly from the command line (one-liners)

Use the `-e` flag for quick experiments:

```bash
sidef -e 'say "Hello!"'
sidef -e 'say (2 ** 10)'
sidef -e 'say 5.primes'
```

### Check the syntax without running

Use `-C` to parse a script without executing it. The parser reports the first syntax error it finds (see [Section 21](#21-error-handling-and-parser-messages)):

```bash
sidef -C hello.sf    # prints "hello.sf syntax OK" when the code is valid
```

### The interactive REPL

Run `sidef` with no arguments (or `sidef -i`) to enter the interactive prompt, where you type code and see the result of every line immediately:

```
$ sidef
Sidef 26.09, running on Linux, using Perl v5.42.1.
Type "help", "copyright" or "license" for more information.
> "Hello!"
#1 = "Hello!"
> 2 + 3
#2 = 5
> 10.primes
#3 = [2, 3, 5, 7]
> #3.reverse
#4 = [7, 5, 3, 2]
> is_prime(2**127 - 1)
#5 = true
>
```

Every result is numbered (`#1`, `#2`, ...), and you can use those numbers in later lines, as in `#3.reverse` above. Press `Ctrl+D` on an empty line, or type `quit`, `exit` or `q`, to leave.

The REPL is great for exploring the language and testing ideas. It can do much more than shown here — multi-line input, tab completion, a persistent history, loading and saving files — all explained in [Section 22](#22-the-repl-in-depth).

### Try it online

If you don't want to install anything, use the online playground: **[https://tio.run/#sidef](https://tio.run/#sidef)**

---

## 5. Comments

Comments are notes in your code that Sidef ignores when running. They're for humans, not computers.

```ruby
# This is a single-line comment.
say "Hello!"    # Comments can go at the end of a line too.

/*
   This is a multi-line comment.
   It can span as many lines as you need.
   Useful for longer explanations.
*/
say "After the comment block."
```

There is also an **embedded comment**, written as `#` followed by a backtick and a bracketed text. It can sit in the middle of an expression:

```ruby
say (1 + #`(just one) 2)    # 3
say (1 + #`[or a pair of square brackets] 2)
```

> 📝 **Note:** In the [REPL](#22-the-repl-in-depth), a `#` followed by a number (like `#3`) is not a comment: it refers to the 3rd result. A `#` followed by a space is still a normal comment.

> 💡 **Good habit:** Write comments to explain *why* your code does something, not just *what* it does. Your future self will thank you.

---

## 6. Variables

Variables store values that your program can use and manipulate. The standard way to declare a variable in Sidef is with the `var` keyword:

```ruby
var num  = 42
var str  = "42"
var bool = true
```

---

### Variable Types

Sidef has four kinds of variables, each with different scoping and lifetime behavior.

#### Lexical Variables

The most common type. Lexical variables are block-scoped — they exist only within the block `{ }` where they are declared.

```ruby
var x = 42
say x         # prints: 42
```

#### Static Variables

Static variables are also block-scoped, but they are only initialized **once**, no matter how many times the block runs.

```ruby
for k in (1..10) {
    static x = (41 + k)   # assigned only on the first iteration (k=1)
    say x                 # always prints: 42
}
```

#### Global Variables

Global variables are accessible from anywhere in your program. Use them sparingly — local or lexical variables are usually a better choice.

```ruby
global x = 42
say x         # prints: 42
```

#### Local Variables

Local variables temporarily override a global variable within a specific block. Once the block ends, the global value is restored.

```ruby
global x = 42
do {
    local x = 100
    say x         # prints: 100  (local value)
}
say x             # prints: 42   (global value restored)
```

---

### Variable Scoping

All variables in Sidef are block-scoped. Inner blocks can see variables from outer blocks, but not the other way around. Declaring a variable with the same name in an inner block **shadows** the outer one — it does not overwrite it.

```ruby
var x = 'o'

do {
    say x          # o  (outer x)
    var x = 'm'
    say x          # m  (middle x)
    do {
        say x      # m  (still middle x)
        var x = 'b'
        say x      # b  (inner x)
    }
    say x          # m  (inner x is gone)
}

say x              # o  (back to outer x)
```

---

### Declare Before Use

Sidef's parser reads your program from top to bottom, and it checks every name **while parsing**, before anything runs. A variable must be declared before the line that uses it; otherwise, the parser stops with an error and suggests similar names:

```ruby
var count = 1
say conut        # Error: variable <conut> is not declared in the current scope
                 # [?] Did you mean: count
```

Two other things the parser reports as warnings (the program still runs):

```ruby
x = 5            # [WARNING] Implicit declaration of global variable `x`
var unused = 3   # [WARNING] var 'unused' has been declared, but not used again
```

Always declare variables with `var`. If you intentionally want an unused variable, start its name with an underscore (`var _unused = 3`) to silence the warning.

> 📝 **Note:** In the [REPL](#22-the-repl-in-depth) both warnings are turned off, and `x = 5` simply creates a variable — convenient for quick experiments.

---

### Declaring Multiple Variables

You can declare several variables at once using parentheses:

```ruby
var (x, y, z) = (3.14, false, "foo")
```

You can also provide **default values**. If the right-hand side is shorter than the left-hand side, the remaining variables keep their defaults:

```ruby
var (x, y=755, z=777) = (666, 655)

say x    # 666
say y    # 655  (overridden by the assignment)
say z    # 777  (default kept, nothing assigned)
```

It's also valid to skip the right-hand side entirely, leaving all variables at their declared defaults:

```ruby
var (
    a = 42,
   *b = (1,2,3,4),          # slurpy array (see below)
   :c = (x => 1, y => 2),   # slurpy hash  (see below)
)

say a   #=> 42
say b   #=> [1,2,3,4]
say c   #=> Hash(x => 1, y => 2)
```

A previously declared variable can even be referenced as a default value for a later one in the same declaration:

```ruby
var (
    a = 42,
    b = (10 + a)    # refers to a above
)

say a   #=> 42
say b   #=> 52
```

---

### Slurpy Variables

Prefixing a variable name with `*` makes it collect a list into an **Array**, and `:` makes it collect key-value pairs into a **Hash**:

```ruby
var *arr  = (1,2,3)              # Array
var :hash = (a => 1, b => 2)     # Hash

say arr    # [1,2,3]
say hash   # Hash(a => 1, b => 2)
```

---

### Working with Variables

Any method called on a variable applies to the value it holds. The variable itself is not changed:

```ruby
var x = 'sidef'
say x.uc    # SIDEF
say x       # sidef  (unchanged)
```

To **modify the variable in place**, append `!` to the method name:

```ruby
var x = 'sidef'
x.uc!
say x       # SIDEF
```

Arithmetic assignment operators also modify variables in place:

```ruby
var x = 5
x += 10
say x       # 15
```

#### The Defined-Or Assignment Operator (`:=`)

`:=` assigns a value only if the variable is currently `nil`. It's commonly used to provide fallback values:

```ruby
var x = nil
x := 42     # x is nil, so it gets assigned 42
x := 99     # x is already defined, so this is ignored
say x       # 42
```

This is especially useful when building a hash of arrays:

```ruby
var hash = Hash()
hash{:key} := [] << (1,2)
hash{:key} := [] << 3
say hash{:key}    #=> [1,2,3]
```

The `:=` operator also returns an **lvalue**, so you can chain further method calls on the result:

```ruby
var hash = Hash()
hash{:key} := 0 -> max!(10)
hash{:key} := 0 -> max!(42)
say hash{:key}    #=> 42
```

#### The Defined-Or Operator (`\\`)

`\\` checks whether a value is defined, without assigning anything:

```ruby
var x = nil
x \\ say "x is not defined"    # prints: x is not defined
```

---

### Deleting Variables

Use the `del` keyword to permanently remove a variable. Any attempt to use it afterward causes a parse-time error:

```ruby
var foo = 42
del foo
say foo    # parse-time error: attempt to use deleted identifier
```

---

### The Topic Variable (`_`)

Every block in Sidef has a pre-declared variable `_` (underscore) that holds the current element being iterated over. You rarely need to write `_` explicitly, because the unary dot (`.`) operator followed by the method name (`.method`) is shorthand for `_.method`:

```ruby
[25, 36, 49].map { .sqrt } \
            .each { .log.say }
```

Here `.sqrt` means `_.sqrt`, and `.log.say` means `_.log.say`. You can also use `_` directly to index into arrays or hashes stored in the topic variable:

```ruby
say [[41,'a'], [42,'b'], [43,'c']].map { .[0] }
#=> [41, 42, 43]

say [Hash(a=>41), Hash(a=>42), Hash(a=>43)].map { .{:a} }
#=> [41, 42, 43]
```

---

### Special Variables

Two built-in variables are always available:

- `ARGV` — command-line arguments passed to the script
- `ENV` — environment variables

```ruby
ARGV.each { |arg| say arg }
say ENV{:HOME}
```

---

### Magic Variables

Sidef exposes some of Perl's special "magic" variables for low-level control over I/O behavior:

```perl
local $/ = nil       # change the input record separator
local $\ = "\n"      # change the output record separator
local $, = "\n"      # change the field separator
say $^PERL           # path to the Perl executable
say $^SIDEF          # path to the Sidef executable
```

---

### File-Handle Constants

These look like variables but are actually I/O handles:

```ruby
STDERR.say("Some error!")
STDOUT.say("Some output...")
STDIN.readline()    # reads one line from standard input
```

`ARGF` reads lines from files passed as arguments, or from standard input if none are given — useful for writing `cat`-like utilities:

```ruby
ARGF.each { |line| say line }
```

`DATA` reads content placed after `__END__` or `__DATA__` in the same file:

```ruby
DATA.each { |line| say "=>> #{line}" }

__DATA__
here are
some data
lines
```

---

### Constants

Sidef provides three ways to declare constants.

#### `const` — Runtime Constants

Declared and initialized at runtime. Once set, they cannot be changed.

```ruby
const pi = 3.14
say pi      # 3.14
```

When declared inside a function, a `const` is re-created on each call, but remains immutable within that call:

```ruby
func f(a) {
    const x = a
    return (x + 2)
}

say f(40)   #=> 42
say f(50)   #=> 52
```

#### `define` — Compile-Time Constants

Evaluated at compile time. The value must be a standalone constant expression. These are the most efficient kind of constant.

```ruby
define PHI =  (1.25.sqrt + 0.5)
define IHP = -(1.25.sqrt - 0.5)

say ((PHI**12 - IHP**12) / (PHI-IHP))   #=> 144
```

Attempting to reassign a `define` constant produces a **compile-time** error (vs. `const`, which gives a runtime error).

#### `enum` — Enumerated Constants

`enum` declares a sequence of constants with automatically incrementing values (starting at 0):

```ruby
enum |Black, White|
say Black   # 0
say White   # 1
```

You can specify a starting value. Each subsequent constant is produced by calling `.inc` on the previous one:

```ruby
enum |α="a", β|
say α   # 'a'
say β   # 'b'
```

All three constant types support the same multi-declaration syntax:

```ruby
const (        # or: define ( ... ) or static ( ... )
    a = 42,
   *b = (1,2,3,4),
   :c = (x => 1, y => 2),
)
```

---

### Variable References

You can take a reference to a variable with `\` and dereference it with `*`:

```ruby
var name = "sidef"
var ref      = \name    # take a reference
var original = *ref     # dereference
```

References are most useful for passing variables into functions so the function can assign a new value to them:

```ruby
func assign2ref(ref, value) {
    *ref = value
}

var x = 10
assign2ref(\x, 20)
say x    # 20
```

The `Ref` type can be used in type signatures to indicate that a parameter should be a variable reference.

---

## 7. Numbers

Sidef has excellent number support. You don't need to worry about separate types for most uses — it handles integers, decimals, and large numbers automatically.

### Integer literals

```ruby
var a = 255          # decimal
var b = 0xff         # hexadecimal (same value: 255)
var c = 0b11111111   # binary      (same value: 255)
var d = 0377         # octal       (same value: 255)
var e = 0o377        # octal, with the explicit prefix

# Underscores make large numbers readable
var million = 1_000_000
var big     = 1_234_567_890
```

### Other number formats

The parser also understands scientific notation, imaginary numbers and superscript exponents:

```ruby
say 1.5e3       # 1500   (scientific notation)
say 3.14f       # 3.14   (an explicit floating-point number, not an exact fraction)
say (2i * 2i)   # -4     (2i is an imaginary number)
say 5²          # 25     (superscript digits are exponents: 5**2)
say 2¹⁰         # 1024
```

### Decimal numbers (exact rational arithmetic)

This is one of Sidef's best features. Decimals are stored as exact fractions internally, so there are no floating-point surprises:

```ruby
say (0.1 + 0.2)           # 0.3  (exact!)
say (0.1 + 0.2 == 0.3)    # true (unlike most languages)
say (1/3 + 1/3 + 1/3)     # 1    (exact fraction arithmetic)
```

### Big integers

Sidef handles arbitrarily large numbers without any special setup:

```ruby
say (2 ** 100)        # 1267650600228229401496703205376
say 50.factorial      # a 65-digit number
say 100!              # a 158-digit number (! is factorial postfix)
```

### Useful number methods

```ruby
say 42.is_even        # true
say 43.is_odd         # true
say abs(-5)           # 5
say 3.14.floor        # 3
say 3.14.ceil         # 4
say 3.75.round        # 4
say 16.sqrt           # 4
say 2.log             # natural logarithm of 2
say 100.log10         # 2  (log base 10)

say 7.is_prime        # true
say 12.is_prime       # false
```

### Special values

```ruby
say Inf     # infinity
say -Inf    # negative infinity
say NaN     # not a number (result of invalid operations)
```

---

## 8. Strings

A string is a piece of text. Sidef has two kinds of string literals.

### Double-quoted strings (support interpolation)

```ruby
var name = "Alice"
say "Hello, #{name}!"           # Hello, Alice!
say "Two plus two is #{(2+2)}"  # Two plus two is 4
say "Tab:\there"                # Tab:    here
say "Newline:\nSecond line"     # prints on two lines
```

Inside `#{}` you can put any Sidef expression:

```ruby
var items = 5
say "You have #{items} item#{(items == 1 ? '' : 's')}."
# You have 5 items.
```

### Single-quoted strings (no interpolation)

```ruby
say 'Hello, #{name}!'    # Hello, #{name}!  (printed literally)
say 'No \n escape here'  # No \n escape here
```

### Concatenation

```ruby
var first = "Hello"
var second = "World"
say (first + ", " + second + "!")    # Hello, World!
```

### String repetition

```ruby
say ("ha" * 3)       # hahaha
say ("-" * 20)       # --------------------
```

### Multi-line strings (heredocs)

```ruby
var message = <<'END'
This is a
multi-line string.
No interpolation here.
END

var name = "Alice"

var greeting = <<-"END"
    Hello, #{name}!
    Welcome to Sidef.
    END
```

The `<<-` form removes up to the closing terminator's indentation from each content line, so align the terminator with the indentation you want removed. A plain `<<END` (or `<<"END"`) interpolates variables, while `<<'END'` does not.

### Quote operators and delimiters

When a string contains many quotes, pick another delimiter with a **quote operator**. After `%q`, `%Q`, `%w`, `%i`, `%r`, `%f` or `%x`, any bracket pair (or any punctuation character) works as the delimiter:

| Syntax | Meaning | Example |
|--------|---------|---------|
| `%q(...)` | string, no interpolation | `%q(it's "quoted" #{no})` |
| `%Q(...)` | string, with interpolation | `%Q(Hello, #{name})` |
| `%w(...)` | array of words | `%w(a b c)` → `["a", "b", "c"]` |
| `%i(...)` | array of integers | `%i(1 2 3)` → `[1, 2, 3]` |
| `%r(...)` | regular expression | `%r(^\d+$)` |
| `%f(...)` | file object | `%f(/tmp/data.txt)` |
| `%x(...)` | run a shell command | `%x(echo hi)` → `"hi\n"` |

```ruby
say %q[single 'quotes' and "double quotes" inside]
say %w{red green blue}
```

The parser reports an unterminated string (a missing closing quote or bracket) as an error, pointing at the place where the string started.

---

## 9. Booleans

Boolean values are simply `true` and `false`.

```ruby
var is_raining = true
var is_sunny   = false

say is_raining    # true
say is_sunny      # false
```

### Falsy values

In Sidef, the following values are **falsy** (treated as false in conditions):

- `false`
- `nil` (the absence of a value)
- `0`
- `""` (empty string)

Everything else is **truthy**.

```ruby
if (0) {
    say "This won't print."
}

if ("hello") {
    say "This will print!"    # prints
}
```

### `nil` — the absence of a value

```ruby
var x = nil
say defined(x)    # false
say (x == nil)    # true

# Conditional assignment: only assign if currently nil
var result = nil
result := compute_value()    # only called if result is nil
```

**Note:** `nil` is not an object, therefore it's not possible to call methods on it.

---

## 10. Operators and Expressions

### Arithmetic operators

```ruby
say (10 + 3)    # 13  addition
say (10 - 3)    # 7   subtraction
say (10 * 3)    # 30  multiplication
say (10 / 3)    # 10/3 (exact fraction)
say (10 % 3)    # 1   modulo (remainder)
say (10 ** 3)   # 1000 exponentiation (power)
```

### Comparison operators

These return `true` or `false`:

```ruby
say (5 == 5)    # true  (equal)
say (5 != 3)    # true  (not equal)
say (5 >  3)    # true  (greater than)
say (5 <  10)   # true  (less than)
say (5 >= 5)    # true  (greater than or equal)
say (5 <= 10)   # true  (less than or equal)
```

### Logical operators

```ruby
say (true && false)    # false  (and — both must be true)
say (true || false)    # true   (or — at least one must be true)
say (!true)            # false  (not — flips true/false)
```

### Increment and decrement

```ruby
var n = 5
n++     # n is now 6
n--     # n is now 5
++n     # n is now 6 (prefix: increments before returning value)
```

### String comparison

```ruby
say ("apple" == "apple")    # true
say ("apple" != "banana")   # true
say ("apple" < "banana")    # true  (alphabetically less than)
say ("banana" > "apple")    # true  (alphabetically greater than)
```

---

## 11. Operator Precedence

Sidef uses conventional operator precedence, similar to Ruby's: multiplication binds tighter than addition, `**` binds tighter than multiplication, and so on. Operators higher in the table below bind tighter. Whitespace normally does not change grouping, except postfix operators bind directly to their operand only when attached: `a + b++` and `a + b ++` group differently.

```ruby
say (1 + 2 * 3)      # 7   → 1 + (2 * 3)
say (1+2 * 3+4)      # 11  → spacing is irrelevant: (1+(2*3))+4
say (-2 ** 2)        # -4  → -(2 ** 2)
say (2 ** 3 ** 2)    # 512 → 2 ** (3 ** 2)   (** is right-associative)
```

### Precedence table (highest to lowest)

| Level | Operators | Notes |
|-------|-----------|-------|
| Postfix / terms | `.method`, `[...]`, `{...}`, `(...)`, `n!`, `x++`, `list...` | binds tightest |
| Prefix | `!` `~` `\` unary `+` `*` `√` `^` | apply to one operand |
| Power | `**` | right-associative |
| Unary minus | `-x` | its argument is parsed at the `**` level |
| Multiplicative | `*` `/` `//` `%` `%%` `÷` ... | `//` is integer division |
| Additive | `+` `-` | |
| Shift | `<<` `>>` | |
| Range | `..` `^..` `..^` `@` `@\|` | `@1..5` is `@(1..5)` |
| Word operators | ``a `method` b``, `\|>`, `\|>>`, `»op»`, `~Zop`, `~Xop` ... | chained from left to right |
| Bitwise AND | `&` | |
| Bitwise OR / XOR | `\|` `^` | |
| Relational | `<` `<=` `>` `>=` `∈` ... | only `<` `<=` `>` `>=` `≤` `≥` are chainable |
| Equality | `==` `!=` `<=>` `~~` `=~` `!~` ... | chainable (`==`, `!=`) |
| Logical AND | `&&` | |
| Logical OR | `\|\|` `\\` | `\\` is the defined-or operator |
| Pair | `:` | builds a pair: `"a":1` |
| Ternary | `?:` | right-associative |
| Assignment | `=` (right-associative); `+=` `-=` `*=` `\|\|=` ... (left-associative) | see the note on `:=` below |
| Low-precedence NOT | `not` | `not a = b` is `not (a = b)` |
| Low-precedence AND | `and` | binds tighter than `or` |
| Low-precedence OR | `or` | |
| Statement modifiers | `if` `unless` `while` `until` | |
| Arrow | `expr -> method` | applies to the whole expression on its left |

### Examples

```ruby
say (2 + 3 * 4)                     # 14   → 2 + (3 * 4)
say (-2 ** 2)                       # -4   → -(2 ** 2)
say (2 ** 3 ** 2)                   # 512  → 2 ** (3 ** 2)
var x = 6
say (x & 1 == 0)                    # true → (x & 1) == 0
var n = 4
say (1..n+1 -> to_a)                # [1, 2, 3, 4, 5] → 1..(n+1)
say (3 ~~ 1..5)                     # true → 3 ~~ (1..5)
say ("a":1)                         # Pair("a", 1)
var (a, b, c, d) = (true, false, "c", "d")
say (a || b ? c : d)                # c    → (a || b) ? c : d
say (true and false or true)        # true → (true and false) or true
say (7 // 2)                        # 3    (integer division)
say (nil \\ 5)                       # 5    (defined-or)
```

### Chained comparisons

Relational operators (`<` `<=` `>` `>=`) can be chained with each other, and so can the equality operators `==` and `!=`. The chain `a < b <= c` means `a < b && b <= c`, and the middle operand is evaluated only once:

```ruby
say (1 < 2 <= 3)     # true → 1 < 2 && 2 <= 3
say (1 != 2 != 3)    # true → 1 != 2 && 2 != 3
```

> 📝 **Note:** Chaining works only inside one class: you can chain relational operators with relational operators, or equality operators with equality operators.

### `and` vs `or`

`and` binds tighter than `or`, and both bind more loosely than assignment:

```ruby
say (true or false and false)   # true  → true or (false and false)
```

> 💡 **Tip:** Unlike Ruby, where `and` and `or` have the same precedence, in Sidef `and` binds tighter than `or`, as in most other languages.

### The `:=` operator

The `:=` operator (assign only if the left-hand side is `nil`) is a special case: it binds **tightly**, to the operand immediately on its right, rather than like `=`:

```ruby
var h = Hash()
h{:k} := [] << (1,2)    # (h{:k} := []) << (1,2)
h{:k} := [] << 3        # (h{:k} := []) << 3
say h{:k}               # [1, 2, 3]

var x
x := 2 * 3              # (x := 2) * 3
say x                   # 2
```

### The arrow operator

The arrow `->` has the lowest precedence of all. It is applied to the *whole* expression on its left, including statement-level words such as `var` or `say`:

```ruby
say (1..5 -> to_a)                    # [1, 2, 3, 4, 5]
say (5 + 3 -> sqrt)                   # 2.828... → (5 + 3).sqrt
var h = Hash()
h{:k} := 0 -> max!(10)
say h{:k}                             # 10
```

### Use parentheses when in doubt

Parentheses are required when you need to override the default precedence, and they can also make your intention clear to anyone reading the code:

```ruby
var area    = (length * width)
var average = ((a + b + c) / 3)
var hyp     = ((a**2 + b**2).sqrt)
var tax     = (price * (1 + tax_rate))
```

---

## 12. Printing Output

```ruby
say "Hello, World!"       # prints with a newline at the end
print "No newline here"   # prints without a newline
say ""                    # prints a blank line
```

### Printing multiple values

```ruby
say ("Name: ", "Alice")      # Name: Alice
say (1, 2, 3)                # 123
say [1, 2, 3]                # [1, 2, 3]
```

### The `>` shorthand

`>` is a shorthand alias for `say`:

```ruby
> "Hello!"    # same as: say "Hello!"
```

### Formatted output

```ruby
var name  = "Alice"
var score = 98.5

say "Player: #{name}, Score: #{score}"
# Player: Alice, Score: 98.5

# Formatting numbers
say "Pi ≈ #{Num.pi.round(-4)}"    # Pi ≈ 3.1416
say "Big: #{(10**20).commify}"   # Big: 100,000,000,000,000,000,000
```

---

## 13. Getting Input

Read a line of input from the user with `read`:

```ruby
print "What is your name? "
var name = read(String)

say "Hello, #{name}!"
```

Read a number:

```ruby
print "Enter a number: "
var n = read(Number)

say "You entered: #{n}"
say "Its square is: #{(n ** 2)}"
```

### A simple interactive example

```ruby
print "Enter your age: "
var age = read(Number)

if (age >= 18) {
    say "You are an adult."
} else {
    say "You are a minor."
}
```

---

## 14. Control Flow

### if / elsif / else

```ruby
var temperature = 22

if (temperature > 30) {
    say "It's hot outside!"
} elsif (temperature > 20) {
    say "It's a nice day."
} elsif (temperature > 10) {
    say "It's a bit chilly."
} else {
    say "It's cold — grab a coat!"
}
```

### Postfix if (inline conditions)

For simple one-line conditions, you can put `if` after the statement:

```ruby
say "You win!" if (score > 100)
say "Game over." if (lives == 0)
var n = read(Number)
die "Must be positive!" if (n < 0)
```

### Ternary operator

A compact way to pick one of two values:

```ruby
var age    = 20
var status = (age >= 18 ? "adult" : "minor")
say status    # adult
```

### given / when (pattern matching)

`given`/`when` is Sidef's switch-like construct. It uses "smart matching" to check each `when` clause:

```ruby
var day = "Monday"

given (day) {
    when ("Saturday") { say "Weekend!" }
    when ("Sunday")   { say "Weekend!" }
    when (/^Mon/)     { say "Start of the work week." }
    else              { say "A regular weekday." }
}
```

You can match against numbers, strings, regex patterns, and more.

### with / orwith (checking for defined values)

`with` runs its block only when the value is defined (not `nil`):

```ruby
var result = some_function()

with (result) { |val|
    say "Got a result: #{val}"
}
orwith (fallback_function()) { |val|
    say "Got fallback: #{val}"
}
else {
    say "Nothing was returned."
}
```

---

## 15. Loops

### while loop

Keeps running as long as the condition is true:

```ruby
var count = 1
while (count <= 5) {
    say "Count: #{count}"
    count++
}
```

Output:
```
Count: 1
Count: 2
Count: 3
Count: 4
Count: 5
```

### do-while loop

Runs the body at least once before checking the condition:

```ruby
var n = 0
do {
    n++
    say n
} while (n < 3)
# prints: 1, 2, 3
```

### for loop — iterating a range

```ruby
for i in (1..5) {
    say "Step #{i}"
}
```

### for loop — iterating an array

```ruby
var fruits = ["apple", "banana", "cherry"]
for fruit in (fruits) {
    say "I like #{fruit}"
}
```

### .times — repeat N times

```ruby
3.times {
    say "Hello!"
}
# prints Hello! three times

5.times { |i|
    say "Iteration #{i}"    # i goes from 0 to 4
}
```

### .each — iterate with a block

```ruby
[10, 20, 30].each { |n|
    say "Value: #{n}"
}
```

### loop — infinite loop with break

```ruby
var n = 1
loop {
    say n
    n++
    break if (n > 5)
}
```

### Loop control: next and break

```ruby
# next: skip to the next iteration
for i in (1..10) {
    next if (i % 2 == 0)    # skip even numbers
    say i
}
# prints: 1, 3, 5, 7, 9

# break: exit the loop early
for i in (1..100) {
    break if (i > 5)
    say i
}
# prints: 1, 2, 3, 4, 5
```

### Ranges with custom steps

```ruby
for i in ((0..20).by(5)) {
    say i    # 0, 5, 10, 15, 20
}

for i in ((10..1).by(-1)) {
    say i    # 10, 9, 8, ..., 1
}
```

### Counting upward: .upto / downward: .downto

```ruby
1.upto(5).each { |i| say i }     # 1 2 3 4 5
5.downto(1).each { |i| say i }   # 5 4 3 2 1
```

---

## 16. Functions

Functions let you name and reuse pieces of code.

### Basic function

```ruby
func greet(name) {
    say "Hello, #{name}!"
}

greet("Alice")    # Hello, Alice!
greet("Bob")      # Hello, Bob!
```

### Return values

The last expression in a function is returned automatically. You can also use `return` explicitly:

```ruby
func add(a, b) {
    (a + b)    # returned automatically
}

func multiply(a, b) {
    return (a * b)    # explicit return
}

var sum     = add(3, 4)         # 7
var product = multiply(3, 4)    # 12
say sum      # 7
say product  # 12
```

### Default parameters

```ruby
func greet(name = "World", greeting = "Hello") {
    say "#{greeting}, #{name}!"
}

greet()                        # Hello, World!
greet("Alice")                 # Hello, Alice!
greet("Bob", "Good morning")   # Good morning, Bob!
```

### Named parameters

You can pass arguments by name, in any order:

```ruby
func make_box(width, height, depth) {
    say "Box: #{width} × #{height} × #{depth}"
}

make_box(width: 10, depth: 5, height: 3)
# Box: 10 × 3 × 5
```

### Variadic functions (any number of arguments)

```ruby
func sum(*numbers) {
    numbers.reduce({ |acc, n| acc + n }, 0)
}

say sum(1, 2, 3)          # 6
say sum(10, 20, 30, 40)   # 100
```

### Type constraints

You can require arguments to be a specific type:

```ruby
func square(Number n) {
    (n ** 2)
}

func shout(String s) {
    s.uc + "!!!"
}

say square(5)       # 25
say shout("hello")  # HELLO!!!
```

If you pass the wrong type, Sidef will raise an error.

### Recursion

A function can call itself — this is called **recursion**:

```ruby
func factorial(n) {
    return 1 if (n <= 1)
    n * factorial(n - 1)
}

say factorial(5)    # 120
say factorial(10)   # 3628800
```

### Memoization with `is cached`

`is cached` makes Sidef automatically remember results so the same calculation is never repeated:

```ruby
func fib(n) is cached {
    return n if (n <= 1)
    fib(n - 1) + fib(n - 2)
}

say fib(10)     # 55
say fib(50)     # 12586269025  (fast, thanks to caching)
say fib(100)    # 354224848179261915075
```

Without `is cached`, `fib(50)` would take an impossibly long time.

### Anonymous functions (lambdas)

Functions can be stored in variables:

```ruby
var double = { |n| 2*n }
var square = { |n| n**2 }
var add    = { |a, b| a + b }

say double(5)      # 10
say square(4)      # 16
say add(3, 7)      # 10
```

### Closures

A closure is a function that "remembers" the variables from where it was created:

```ruby
func make_counter(start = 0) {
    var count = start
    func {
        count++
        say "Count: #{count}"
    }
}

var counter_a = make_counter()
var counter_b = make_counter(10)

counter_a()    # Count: 1
counter_a()    # Count: 2
counter_b()    # Count: 11
counter_a()    # Count: 3  (independent from counter_b)
```

---

## 17. Arrays

An array is an ordered list of values. Arrays can hold any mix of types.

### Creating arrays

```ruby
var fruits   = ["apple", "banana", "cherry"]
var numbers  = [1, 2, 3, 4, 5]
var mixed    = [1, "hello", true, 3.14]
var empty    = []
```

### Accessing elements

Arrays are **zero-indexed** — the first element is at index 0:

```ruby
var fruits = ["apple", "banana", "cherry", "date"]

say fruits[0]     # apple   (first)
say fruits[1]     # banana  (second)
say fruits[-1]    # date    (last)
say fruits[-2]    # cherry  (second to last)
```

### Modifying arrays

```ruby
var arr = [1, 2, 3]

arr.push(4)        # add to end   → [1, 2, 3, 4]
arr.pop            # remove last  → [1, 2, 3]
arr.unshift(0)     # add to start → [0, 1, 2, 3]
arr.shift          # remove first → [1, 2, 3]

arr[1] = 99        # replace by index → [1, 99, 3]
```

### Useful array methods

```ruby
var nums = [3, 1, 4, 1, 5, 9, 2, 6]

say nums.length           # 8
say nums.sort             # [1, 1, 2, 3, 4, 5, 6, 9]
say nums.reverse          # [6, 2, 9, 5, 1, 4, 1, 3]
say nums.sum              # 31
say nums.min              # 1
say nums.max              # 9
say nums.uniq             # [3, 1, 4, 5, 9, 2, 6]  (remove duplicates)
say nums.first            # 3
say nums.last             # 6
say nums.first(3)         # [3, 1, 4]
```

### Functional array methods

These are the methods you'll use most often with arrays:

**`map`** — transform every element:

```ruby
var numbers = [1, 2, 3, 4, 5]
var squared = numbers.map { |n| (n ** 2) }
say squared    # [1, 4, 9, 16, 25]

var names   = ["alice", "bob", "carol"]
var uppered = names.map { .uc }
say uppered    # ["ALICE", "BOB", "CAROL"]
```

**`grep`** — keep only elements that match a condition:

```ruby
var numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]

var evens  = numbers.grep { .is_even }
var odds   = numbers.grep { .is_odd }
var big    = numbers.grep { |n| n > 5 }

say evens    # [2, 4, 6, 8, 10]
say odds     # [1, 3, 5, 7, 9]
say big      # [6, 7, 8, 9, 10]
```

**`reduce`** — combine all elements into one value:

```ruby
var numbers = [1, 2, 3, 4, 5]

var sum     = numbers.sum
var product = numbers.prod

say sum       # 15
say product   # 120
```

**`each`** — loop over every element:

```ruby
["red", "green", "blue"].each { |color|
    say "Color: #{color}"
}
```

**`each_kv`** — loop with both index and value:

```ruby
["a", "b", "c"].each_kv { |k,v|
    say "#{k}: #{v}"
}
# 0: a
# 1: b
# 2: c
```

### Joining and splitting

```ruby
var words = ["Hello", "World", "from", "Sidef"]
say words.join(" ")     # Hello World from Sidef
say words.join(", ")    # Hello, World, from, Sidef
say words.join          # HelloWorldfromSidef

# word arrays with %w notation (shorthand for array of strings)
var fruits = %w(apple banana cherry)
# same as: ["apple", "banana", "cherry"]
```

### Slices

```ruby
var arr = [10, 20, 30, 40, 50]

say arr.slice(1,3)      # [20, 30, 40]  (indices 1 to 3)
say arr.slice(0, -2)    # [10, 20, 30]  (indices 0 to 2 from the end)
say arr.slice(2)        # [30, 40, 50]  (from index 2 to the end)
```

### Checking membership

```ruby
var fruits = ["apple", "banana", "cherry"]

say fruits.contains("banana")    # true
say fruits.contains("grape")     # false
say fruits.index("cherry")       # 2  (position of element)
```

### Ranges as arrays

```ruby
say (1..5)          # RangeNum(1, 5, 1)
say @(1..5)         # [1, 2, 3, 4, 5]
say (1..5 -> to_a)  # [1, 2, 3, 4, 5]
```

---

## 18. Hashes (Dictionaries)

A hash stores key-value pairs. Keys are usually strings (or symbols), and values can be anything.

### Creating a hash

```ruby
var person = Hash(
    name => "Alice",
    age  => 30,
    city => "London",
)
```

### Accessing values

```ruby
say person{:name}    # Alice
say person{:age}     # 30
say person{:city}    # London
```

### Adding and changing values

```ruby
person{:email} = "alice@example.com"    # add new key
person{:age}   = 31                     # update existing key
```

### Checking if a key exists

```ruby
say person.has(:name)       # true
say person.has(:phone)      # false
```

### Removing a key

```ruby
person.delete(:city)
```

### Listing keys and values

```ruby
say person.keys      # ["name", "age", "email"]  (order may vary)
say person.values    # ["Alice", 31, "alice@example.com"]
say person.len       # 3
```

### Iterating a hash

```ruby
person.each { |key, value|
    say "#{key}: #{value}"
}
```

### Practical hash example

```ruby
# Count word frequencies
var text  = "the cat sat on the mat the cat"
var words = text.split(" ")
var freq  = Hash()

words.each { |word|
    freq{word} := 0    # set to 0 if not yet defined
    freq{word}++
}

freq.keys.sort.each { |word|
    say "#{word}: #{freq{word}}"
}
# cat: 2
# mat: 1
# on:  1
# sat: 1
# the: 3
```

---

## 19. String Operations

### Common string methods

```ruby
var s = "Hello, World!"

say s.uc            # HELLO, WORLD!  (uppercase)
say s.lc            # hello, world!  (lowercase)
say s.length        # 13
say s.reverse       # !dlroW ,olleH
say s.trim          # removes leading/trailing whitespace

say s.contains("World")      # true
say s.begins_with("Hello")   # true
say s.ends_with("!")         # true
say s.index("World")         # 7  (position where it starts)
```

### Searching and replacing

```ruby
var text = "I like cats and cats like me."

say text.sub("cats", "dogs")          # I like dogs and cats like me.  (first only)
say text.gsub("cats", "dogs")         # I like dogs and dogs like me.  (all)
say text.gsub(/cats?/, "animals")     # with regex pattern
```

### Splitting and joining

```ruby
var csv = "Alice,30,London"
var parts = csv.split(",")
say parts[0]    # Alice
say parts[1]    # 30
say parts[2]    # London

say parts.join(" | ")    # Alice | 30 | London
```

### Extracting substrings

```ruby
var s = "Hello, World!"
say s.substr(0,5)     # Hello  (start, length)
say s.substr(7,5)     # World  (start, length)
```

### Regular expressions (pattern matching)

Regular expressions let you match complex text patterns:

```ruby
var email = "user@example.com"

if (email =~ /\w+@\w+\.\w+/) {
    say "Valid email format."
}

# Capture parts of a match
var date  = "2024-03-15"
var match = date.match(/(\d{4})-(\d{2})-(\d{2})/)
say "Year:  #{match[0]}"    # 2024
say "Month: #{match[1]}"    # 03
say "Day:   #{match[2]}"    # 15
```

### Useful string conversions

```ruby
say "42".to_i       # converts string to integer: 42
say "3.14".to_r     # converts string to rational:  3.14
say "3+4i".to_n     # converts string to number:  3 + 4i
say "3/4".to_n      # converts string to number:  3/4
say 42.to_s         # converts number to string: "42"
say 255.base(16)    # convert to hex string: "ff"
say 255.base(2)     # convert to binary string: "11111111"
```

---

## 20. Working with Files

### Reading a file

```ruby
# Read the entire file as a string
var content = File("myfile.txt").read(:utf8)
say content

# Read line by line (memory efficient for large files)
var i = 0; File("myfile.txt").open_r.each { |line|
    say "#{'%2d' % ++i}. #{line}"
}

# Read all lines into an array
var lines = File("myfile.txt").open_r.lines
say "File has #{lines.len} lines."
```

### Writing a file

```ruby
# Write (overwrites any existing content)
File("output.txt").write("Hello, File!\n")

# Append (adds to the end without erasing)
File("output.txt").append("Second line.\n")
```

### Checking if a file exists

```ruby
var f = File("data.txt")

if (f.exists) {
    say "File found! Size: #{f.size} bytes."
    var content = f.read
    say content.len
} else {
    say "File not found."
}
```

### Practical file example

```ruby
# Save a shopping list to a file and read it back
var list = ["apples", "bread", "milk", "eggs"]
File("shopping.txt").write(list.join("\n") + "\n")

say "Saved shopping list. Reading it back:"
File("shopping.txt").open_r.each { |line|
    say "- #{line.trim}"
}
```

---

## 21. Error Handling and Parser Messages

Use `try` and `catch` to handle errors gracefully:

```ruby
try {
    die "something wrong"
}
catch { |error|
    say "An error occurred: #{error}"
}
```

### Raising errors yourself

```ruby
func divide(a, b) {
    die "Cannot divide by zero!" if (b == 0)
    (a / b)
}

try {
    say divide(10, 2)    # 5
    say divide(10, 0)    # raises error
}
catch { |msg|
    say "Error: #{msg}"
}
```

### Assertions (for debugging)

```ruby
var x = 5
assert(x > 0, "x must be positive")
assert_eq(x, 5, "x must be 5")
assert_ne(x, 0, "x must not be zero")
```

If an assertion fails, the program stops with a clear message.

### Two kinds of errors

Sidef reports problems at two different moments:

| Kind | When | What happens | Can `try`/`catch` handle it? |
|------|------|--------------|------------------------------|
| **Syntax error** | while the **parser** reads your code, before anything runs | nothing is executed; you get a detailed message | no — fix the code |
| **Runtime error** | while the program is running (`die`, calling a missing method, ...) | the program stops, unless caught | yes |

```ruby
class Foo { method bar { 1 } }

try { Foo().baz }                              # a runtime error...
catch { |err| say "caught: #{err}" }           # ...that can be caught
# caught: [AUTOLOAD] Undefined method `Foo#baz' called from Runtime#__ANON__()
# [?] Did you mean: bar
```

### Reading a syntax error

Because the parser checks the whole program first, a typo on the last line is reported before the first line runs. Here is a typical message:

```
Your code needs more coffee. Or maybe you do.

File : script.sf
Line : 2 : 5
Error: variable <conut> is not declared in the current scope

~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
say conut
    ^
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
[?] Did you mean: count
```

- The first line is a random, light-hearted remark — it is only decoration and changes from run to run.
- `File` and `Line : 2 : 5` give the file, the line, and the column of the error.
- `Error:` explains the problem (and sometimes adds a reason after a comma).
- The line of code is shown with a `^` pointing to the exact position.
- `[!] Hint:` gives a suggestion for a frequent mistake, and `[?] Did you mean:` lists similar names that exist (variables, keywords and built-in classes).

### Common messages

| Message | Usual cause |
|---------|-------------|
| `variable <x> is not declared in the current scope` | a typo, or the variable is declared in another block, or after its first use |
| `unbalanced parenthesis, the '(' opened here has no matching ')'` | a missing closing bracket — the `^` marks the **opening** one |
| `unbalanced right bracket, unexpected ']'` | a closing bracket with no opener, or the wrong kind of bracket |
| `can't find the quoted string terminator` | a string that is never closed |
| `unknown keyword` | a word from another language, such as `elif` |
| `can't find the block of the 'for' loop` | the `{...}` after a method call was taken as that method's block; put the loop expression in parentheses: `for x in (a.map) {...}` |

The parser knows the habits of programmers coming from other languages, and answers with a hint:

```
let x = 5        # [!] Hint: to declare a variable, use: var name = value
def foo() { }    # [!] Hint: to declare a function, use: func name(args) {...}
x = undef        # [!] Hint: the undefined value is written `nil`
if (a) {...} elif (b) {...}    # [!] Hint: use `elsif` (or `else if`) instead
```

> 💡 **Tip:** When there are several errors, fix only the **first** one and run again — the later ones are often a consequence of it.

### Warnings

A warning does not stop the program, but it points at code that is probably a mistake:

```
[WARNING] var 'unused' has been declared, but not used again at script.sf line 1
[WARNING] Implicit declaration of global variable `x` at script.sf line 4
```

Use `sidef -w script.sf` to print a stack backtrace with every warning, or `sidef -W script.sf` to treat warnings as fatal errors.

### Checking a file without running it

```bash
sidef -C script.sf    # script.sf syntax OK
```

This is a quick way to find syntax errors in a long script, without running (or waiting for) anything.

---

## 22. The REPL in Depth

The **REPL** (Read-Eval-Print Loop) reads a piece of code, evaluates it, prints the result, and waits for the next one. Section 4 showed the basics; this section covers everything else. The REPL is the fastest way to learn Sidef: try a method, look at the result, and adjust.

### Starting and leaving

```bash
sidef               # start the REPL
sidef -i            # same thing, with the explicit flag
sidef -i lib.sf     # run lib.sf first, then continue interactively
sidef -P 100 -i     # the usual options work too (here: 400 bits of precision)
```

When the prompt `>` appears, type any Sidef code and press Enter. To leave, type `quit`, `exit` or `q`, or press `Ctrl+D` on an empty line.

> ⚠️ **Warning:** `Ctrl+C` does not just cancel the current line — it terminates the whole session, together with all your variables. Use `# save` (below) to keep your work.

### Reading the results

Every value that a line produces is printed as `#N = value`, where `N` is the number of the result:

```
> 2 ** 100
#1 = 1267650600228229401496703205376
> "hello".uc
#2 = "HELLO"
> 3.14
#3 = 157/50
> sqrt(2)
#4 = 1.41421356237309504880168872420969807856967187538f
> [1, 2, 3].map { _ * 2 }
#5 = [2, 4, 6]
> (1, 2, 3)
#6 = (1, 2, 3)
> nil
#7 = nil
```

The values are printed in their *code form*, which is what you would type to create them:

- strings are quoted, so `"7"` and `7` are easy to tell apart;
- decimals are exact fractions (`3.14` is `157/50`), as explained in [Section 7](#7-numbers);
- **floating-point** results end with an `f` (`sqrt(2)` above), so you can tell exact from approximate values at a glance;
- a line that produces several values shows them in parentheses.

A statement that prints something, like `say`, prints its output first, and then its own result (which is `true`):

```
> say "hi"
hi
#8 = true
```

**Hiding a result.** End a line with a semicolon, and the result is not printed:

```
> var big = 2 ** 1000;
> big.len
#10 = 302
```

> 📝 **Note:** A hidden result still gets a number (above, `var big = ...;` was `#9`), so the numbering never changes depending on the semicolon. Function and class declarations also produce a value; end them with `;` to keep the screen clean.

### Reusing results: `#N`

Write `#N` to use the N-th result in a new line. A negative number counts from the end, so `#-1` is the last result:

```
> 10.primes
#1 = [2, 3, 5, 7]
> #1.reverse
#2 = [7, 5, 3, 2]
> #-1.sum
#3 = 17
> #1 + #2
#4 = [2, 3, 5, 7, 7, 5, 3, 2]
> #99
Error: invalid reference to the value #99, the history has 4 values
```

Because the REPL's own parser understands `#N`, it works anywhere an expression is allowed (and it is not a comment, as long as a digit follows the `#`). It does not exist in script files.

### Variables, functions and classes persist

Everything you declare at the top level stays available in the following lines:

```
> var x = 42
#1 = 42
> var y = (x + 10)
#2 = 52
> func double(n) { n * 2 };
> double(x)
#4 = 84
> class Rect(w, h) { method area { w * h } };
> Rect(3, 4).area
#6 = 12
```

Behind the scenes, the parser turns the top-level declarations (`var`, `const`, `static`, `define`) into global variables, so they survive from one line to the next. Variables declared **inside a block** are still lexical, exactly as in a script:

```
> { var t = 1 };
> t
Error: variable <t> is not declared in the current scope
```

Two conveniences of the REPL that a script does not have:

- You can create a variable with a plain assignment (`x = 5`), without any warning.
- Unused variables are not reported.

You can also redeclare a variable with the same name, to start over with a new value.

> ⚠️ **Heads-up:** The words `help`, `reset`, `quit`, `exit`, `q`, `copyright` and `license` are REPL commands. If you declare a variable with one of these names (for example `var q = 5`), the variable is used when you type its name; otherwise, the command runs.

### Multi-line input

You do not need a special mode for multi-line code. After each line, the **parser decides if the code is complete**. If it ended in the middle of something — inside an open bracket, a block, a string or a heredoc, or right after an operator — the REPL asks for another line, and the prompt changes from `> ` to a blank continuation prompt:

```
> func factorial(n) {
      n == 0 ? 1 : n * factorial(n - 1)
  };
> factorial(20)
#2 = 2432902008176640000
> [1, 2, 3].map { |n|
      n ** 2
  }
#3 = [1, 4, 9]
> 1 +
  2
#4 = 3
> var s = "first line
  second line"
#5 = "first line\nsecond line"
```

With the GNU readline library installed, the new line is even pre-indented according to the depth of the open brackets (set `SIDEF_REPL_INDENT=0` to turn this off).

A multi-line input is evaluated as one unit, and it is stored as **one entry** in the history.

If the code contains a real mistake (not just a missing piece), the REPL reports the error right away and forgets everything the failed code declared (the messages below are shortened to the `Error:` line):

```
> var a = 1; oops
Error: variable <oops> is not declared in the current scope
> a
Error: variable <a> is not declared in the current scope
```

A *runtime* error (`die`, a missing method, ...) is printed too, and the session continues:

```
> die "boom"
boom at -i line 1
> 1 + 1
#6 = 2
```

### Tab completion

Press `Tab` to complete what you are typing (this needs the `Term::ReadLine::Gnu` Perl module; without it, the REPL still works, but without completion):

| You type | Result |
|----------|--------|
| `dou<Tab>` | names visible in the current scope: your variables and functions, keywords, built-in classes |
| `Arra<Tab>` | `Array` |
| `retur<Tab>` | `return` |
| `rese<Tab>` | `reset` (the REPL commands are completed too) |
| `x.is_pr<Tab>` | the **methods** of the value of `x` (also works for classes, like `Num.`, and for literals) |
| `"/tmp/da<Tab>` | file names, when the cursor is inside a string |
| `\pi<Tab>` | `π` — LaTeX-style names become Unicode symbols |

Other symbols work the same way: `\alpha` → `α`, `\le` → `≤`, `\sqrt` → `√`, `\infty` → `∞`, `\in` → `∈`. Pressing `Tab` twice lists all the possible completions.

### History

- Use the `↑` and `↓` keys to move through the previous lines. A multi-line input comes back as a single entry, so you can fix a long definition and run it again.
- `Ctrl+R` searches the history (a GNU readline feature).
- The history is saved between sessions in the file `sidef_history.txt`, in the configuration directory of Sidef (`~/.config/sidef/` by default; you can change it with the `SIDEF_CONFIG_DIR` environment variable).

> 📝 **Note:** The history of *lines* (`↑`/`↓`) is different from the history of *results* (`#N`). The first one is saved on disk; the second one lives only as long as the session.

### Measuring time: `##`

Type `##` after any computation to see how long it took:

```
> factor(2**128 + 1)
#1 = [59649589127497217, 5704689200685129054721]
> ##
  ***   last result computed in 0.158477 seconds
```

### Working with files

| Command | What it does |
|---------|--------------|
| `# load file.sf` | feeds the file to the REPL **line by line**, as if you typed it; every result is printed |
| `# exec file.sf` | runs the **whole file** as one program in the current session; only the last result is printed |
| `# save file.sf` | saves all the code that was accepted in this session to a file |

All three keep the session's state: after `# load lib.sf`, the functions and variables from `lib.sf` are available.

If `lib.sf` contains these two lines:

```ruby
func greet(name) { "Hello, #{name}!" };
var answer = 42;
```

then the session can continue like this:

```
> # load lib.sf
> greet("World")
#3 = "Hello, World!"
> answer + 1
#4 = 43
> # save session.sf
** Created file: session.sf
```

(The results of `# load` are numbered too — in this example, the two hidden lines took `#1` and `#2`.)

`sidef -i lib.sf` does the same as `# load lib.sf` right at the start.

A good workflow for a new idea is: experiment in the REPL, run `# save idea.sf`, and then open the file in an editor and clean it up — remove the failed attempts, add comments, and declare the variables properly.

### Getting help inside the REPL

| Command | What it does |
|---------|--------------|
| `?expression` | shows the documentation of the class of the expression, e.g. `?"text"` (String) or `?10.primes` (Array) |
| `help` | opens the interactive help (`help>` prompt) in a separate environment — enter a built-in class or a self-contained expression; use `?expression` for the current REPL's variables and functions; type `quit` to return |
| `copyright`, `license` | show the copyright and the license |

The same interactive help is available from the shell with `sidef -H`. The documentation is displayed with `perldoc` (or `man`).

### Starting over: `reset`

`reset` throws away all the variables, functions, classes and results, and starts with a fresh session. Use `# save` first if you want to keep anything.

### Quick reference

| Input | Meaning |
|-------|---------|
| `#N`, `#-1` | the N-th result, the last result |
| `code;` | evaluate `code`, but do not print the result |
| `##` | the time of the last evaluation |
| `# load f`, `# exec f`, `# save f` | load a file line by line, run a whole file, save the session |
| `?expr`, `help` | documentation |
| `reset` | start over |
| `quit`, `exit`, `q`, `Ctrl+D` | leave |
| `Tab` | complete names, methods, files, `\alpha` symbols |
| `↑` `↓` | the history of lines |

### Try it yourself

1. Start `sidef`, type `1..10`, then `#1.map { _**2 }`, then `#-1.sum` — the result should be `385`.
2. Define `func square(n) { n * n };` and call `square(12)`.
3. Type `var words = %w(apple banana cherry);` and then `words.<Tab>` to see the available methods.
4. Write a function over several lines, run `# save mine.sf`, and run it from the shell with `sidef mine.sf`.

---

## 23. A Taste of Sidef's Math Powers

One of Sidef's greatest strengths is its built-in mathematical capabilities. Here's a brief preview — these work out of the box, no libraries needed.

### Primes

```ruby
say 17.is_prime           # true
say 30.primes             # [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]
say primes(100, 150)      # all primes between 100 and 150
say 1000.prime            # 7919  (the 1000th prime)
say prime_count(10**6)    # 78498 (number of primes up to a million)
```

### Factorization

```ruby
say factor(360)            # [2, 2, 2, 3, 3, 5]
say factor_exp(360)        # [[2,3],[3,2],[5,1]]  (prime, exponent pairs)
say divisors(36)           # [1, 2, 3, 4, 6, 9, 12, 18, 36]
say euler_phi(36)          # 12  (Euler's totient)
```

### GCD, LCM

```ruby
say gcd(48, 18)    # 6
say lcm(4,  6)     # 12
```

### Big numbers

```ruby
say (2 ** 1000)           # a 302-digit number
say 100.factorial         # a 158-digit number
say (10 ** 100)           # a googol
```

### Mathematical constants and functions

```ruby
say Num.pi              # π ≈ 3.14159265358979...
say Num.e               # e ≈ 2.71828182845904...
say sqrt(2)             # √2 ≈ 1.41421356237309...
say sin(Num.pi / 2)     # 1
say cos(0)              # 1
say log(Num.e)          # 1
say log(2.718281828)    # ≈ 1  (natural log)
```

### Number bases

```ruby
say 255.base(2)       # "11111111"  (binary)
say 255.base(16)      # "ff"        (hexadecimal)
say 255.base(8)       # "377"       (octal)
say "ff".to_num(16)   # 255         (hex string to integer)
```

---

## 24. Beginner Projects to Try

Work through these projects to practice what you've learned. They're ordered roughly from easiest to most challenging.

---

### Project 1: Temperature Converter

```ruby
func celsius_to_fahrenheit(c) {
    ((c * 9/5) + 32)
}

func fahrenheit_to_celsius(f) {
    ((f - 32) * 5/9)
}

print "Enter temperature in Celsius: "
var c = read(Number)

say "#{c}°C = #{celsius_to_fahrenheit(c).round(-2)}°F"
say "#{c}°C = #{(c + 273.15).round(-2)} K"
```

---

### Project 2: FizzBuzz

A classic exercise: for each number 1–100, print "Fizz" if divisible by 3, "Buzz" if by 5, "FizzBuzz" if by both, otherwise the number:

```ruby
for i in (1..100) {
    say given (i) {
        case (i%15 == 0) { "FizzBuzz" }
        case (i%5  == 0) { "Buzz" }
        case (i%3  == 0) { "Fizz" }
        else { i }
    }
}
```

---

### Project 3: Simple Calculator

```ruby
func calculate(a, op, b) {
    given (op) {
        when ("+") { (a + b) }
        when ("-") { (a - b) }
        when ("*") { (a * b) }
        when ("/") {
            die "Cannot divide by zero!" if (b == 0)
            (a / b)
        }
        else { die "Unknown operator: #{op}" }
    }
}

print "First number:  "
var a = read(Number)
print "Operator (+, -, *, /): "
var op = read(String)
print "Second number: "
var b = read(Number)

try {
    say "Result: #{calculate(a, op, b)}"
}
catch { |msg|
    say "Error: #{msg}"
}
```

---

### Project 4: Guess the Number

```ruby
var secret = (1..100).rand    # random number between 1 and 100
var guesses = 0

say "I'm thinking of a number between 1 and 100."
say "Can you guess it?"

loop {
    print "Your guess: "
    var guess = read(Number)
    guesses++

    if (guess < secret) {
        say "Too low! Try higher."
    } elsif (guess > secret) {
        say "Too high! Try lower."
    } else {
        say "Correct! You got it in #{guesses} guess#{(guesses == 1 ? '' : 'es')}!"
        break
    }
}
```

---

### Project 5: Simple Statistics

```ruby
func stats(data) {
    var n    = data.len
    var mean = (data.sum / n)

    var sorted   = data.sort
    var median   = (n.is_odd
        ? sorted[n / 2]
        : ((sorted[(n/2) - 1] + sorted[n/2]) / 2)
    )

    var variance = (data.map { |x| ((x - mean)**2) }.sum / n)
    var std_dev  = variance.sqrt

    Hash(
        count   => n,
        sum     => data.sum,
        mean    => mean.round(-4),
        median  => median,
        min     => data.min,
        max     => data.max,
        std_dev => std_dev.round(-4),
    )
}

var data = [4, 8, 15, 16, 23, 42]
var s    = stats(data)

say "Count:   #{s{:count}}"
say "Sum:     #{s{:sum}}"
say "Mean:    #{s{:mean}}"
say "Median:  #{s{:median}}"
say "Min:     #{s{:min}}"
say "Max:     #{s{:max}}"
say "Std Dev: #{s{:std_dev}}"
```

---

### Project 6: Fibonacci Sequence

```ruby
# Method 1: Simple recursive with caching
func fib(n) is cached {
    return n if (n <= 1)
    fib(n - 1) + fib(n - 2)
}

say "First 15 Fibonacci numbers:"
say fib.map(0..14)

# Method 2: Iterative
func fib_sequence(count) {
    var result = [0, 1]
    while (result.len < count) {
        result.push(result[-1] + result[-2])
    }
    result.first(count)
}

say fib_sequence(20)
```

---

### Project 7: Prime Explorer

```ruby
say "=== Prime Number Explorer ==="
say ""

# First 20 primes
say "First 20 primes:"
say 20.pn_primes
say ""

# Check if numbers are prime
[2, 7, 13, 25, 97, 100, 101].each { |n|
    var status = (n.is_prime ? "prime" : "not prime")
    say "#{n} is #{status}"
}
say ""

# Factorize some numbers
[12, 60, 100, 360, 2310].each { |n|
    say "#{n} = #{factor(n).join(' × ')}"
}
say ""

# Twin primes (pairs that differ by 2)
say "Twin prime pairs up to 100:"
var prev = 2
primes(3, 100).each { |p|
    say "(#{prev}, #{p})" if ((p - prev) == 2)
    prev = p
}
```

---

### Project 8: Word Frequency Counter

```ruby
# Count and display word frequencies from a string

var text = <<'END'
To be or not to be that is the question
Whether tis nobler in the mind to suffer
The slings and arrows of outrageous fortune
Or to take arms against a sea of troubles
END

var words = text.lc.split(/\W+/).grep { .len > 0 }
var freq  = Hash()

words.each { |w|
    freq{w} := 0 ++
}

say "Word frequencies (sorted by count, descending):"
say ("=" * 35)

freq.keys \
    .sort_by { |k| -freq{k} } \
    .first(10) \
    .each { |word|
        var count = freq{word}
        var bar   = "█" * count
        say "#{ '%-12s' % word } #{bar} (#{count})"
    }
```

---

### Project 9: Sierpinski Triangle

This draws a famous fractal pattern using simple string operations:

```ruby
func sierpinski(n) {
    var rows = ["*"]
    n.times { |i|
        var sp   = (" " * (2**i))
        rows = (rows.map { |r| (sp + r + sp) } +
                rows.map { |r| (r + " " + r) })
    }
    rows.join("\n")
}

say sierpinski(4)
```

---

## 25. Where to Learn More

You've covered the fundamentals! Here's where to go next.

### Documentation & Learning Resources

| Resource | Description |
|----------|-------------|
| 📘 [Sidef GitBook](https://trizen.gitbook.io/sidef-lang/) | The complete language reference — covers everything |
| 📝 [Advanced Guide](https://github.com/trizen/sidef/blob/master/SIDEF_ADVANCED_GUIDE.md) | Comprehensive language tutorial |
| 📕 [Full PDF Documentation](https://github.com/trizen/sidef/releases/download/26.09/sidef-documentation.pdf) | Offline PDF version of the complete language documentation |
| 📑 [Number Theory Cheatsheet](https://github.com/trizen/sidef/blob/master/NUMBER_THEORY_CHEATSHEET.md) | Quick reference for Sidef's number theory functions |
| 📚 [Number Theory Guide](https://github.com/trizen/sidef/blob/master/NUMBER_THEORY_GUIDE.md) | Deep dive into Sidef's mathematical superpowers |
| 🔢 [Number Theory Reference](https://github.com/trizen/sidef/blob/master/NUMBER_THEORY_REFERENCE.md) | Complete function reference for number theory |
| 📄 [Computational Algebra Guide](https://github.com/trizen/sidef/blob/master/COMPUTATIONAL_ALGEBRA_GUIDE.md) | Complete guide for computational algebra |

### Additional resources

| Resource | Description |
|----------|-------------|
| 📂 [sidef-scripts](https://github.com/trizen/sidef-scripts) | Hundreds of real Sidef programs — the best way to learn by reading |
| 🌹 [RosettaCode — Sidef](https://rosettacode.org/wiki/Sidef) | Classic programming tasks solved in Sidef, side-by-side with other languages |
| 📄 [Sidef::Types::Number::Number](https://metacpan.org/pod/Sidef::Types::Number::Number) | Full documentation for the Number class |

### Community

| Resource | Description |
|----------|-------------|
| 💬 [GitHub Discussions](https://github.com/trizen/sidef/discussions) | Ask questions, share ideas, get help |
| 🐛 [GitHub Issues](https://github.com/trizen/sidef/issues) | Bug reports and feature requests |
| 📦 [MetaCPAN](https://metacpan.org/pod/Sidef) | CPAN package page with additional documentation |
| 🧪 [Try It Online](https://tio.run/#sidef) | Experiment without installing anything |

### What to explore next

Once you're comfortable with the basics here, the natural next steps are:

1. **Object-oriented programming** — classes, inheritance, methods
2. **Modules and namespaces** — organizing larger programs
3. **Lazy evaluation** — working with infinite sequences efficiently
4. **Number theory** — Sidef's extraordinary built-in math functions
5. **Perl module integration** — using any CPAN library from Sidef

All of these are covered in detail in the **Sidef Advanced Guide** and the official book.

---

<div align="center">

**You're ready to start coding! Happy hacking with Sidef. 🚀**

*Start with small programs, experiment freely in the REPL, and don't be afraid to break things — that's how you learn.*

</div>

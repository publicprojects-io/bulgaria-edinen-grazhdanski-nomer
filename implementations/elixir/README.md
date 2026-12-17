# bulgaria-edinen-grazhdanski-nomer-with-elixir

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in Elixir.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Elixir twin of the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.

**Where to find it:** Bulgarian national identity card (Лична карта), passport, driving licence, and birth certificate.

| | |
|---|---|
| Country | Bulgaria (България), ISO 3166 code `BG` |
| Identifier | Uniform Civil Number (EGN) |
| Native name | Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Add the package to the dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:bulgaria_edinen_grazhdanski_nomer, "~> 0.1.0"}
  ]
end
```

The package needs Elixir 1.15 or later and has no dependencies. Its module is `PublicProjects.BulgariaEdinenGrazhdanskiNomer`.

## Quick start

```elixir
iex> alias PublicProjects.BulgariaEdinenGrazhdanskiNomer
iex> BulgariaEdinenGrazhdanskiNomer.validate("7523169263")
:ok
iex> BulgariaEdinenGrazhdanskiNomer.valid?("7523169263")
true
iex> BulgariaEdinenGrazhdanskiNomer.validate("§523169263")
{:error, :characters}
```

## Tutorial

### 1. Validate what the user typed

```elixir
iex> alias PublicProjects.BulgariaEdinenGrazhdanskiNomer
iex> typed = "7523169263"
iex> BulgariaEdinenGrazhdanskiNomer.validate(typed)
:ok
iex> BulgariaEdinenGrazhdanskiNomer.valid?(typed)
true
```

### 2. Tell the user what is wrong

```elixir
iex> alias PublicProjects.BulgariaEdinenGrazhdanskiNomer
iex> message = fn
...>   :ok -> nil
...>   {:error, :characters} -> "This number contains characters that are not allowed."
...>   {:error, :length} -> "This number has the wrong number of characters."
...>   {:error, :checksum} -> "This number looks mistyped: its check digit does not match."
...>   {:error, :date} -> "The date of birth in this number is not a real date."
...>   {:error, :structure} -> "This number does not follow the issuing rules."
...> end
iex> message.(BulgariaEdinenGrazhdanskiNomer.validate("§523169263"))
"This number contains characters that are not allowed."
```

### 3. Keep the validated value

```elixir
iex> alias PublicProjects.BulgariaEdinenGrazhdanskiNomer
iex> {:ok, id} = BulgariaEdinenGrazhdanskiNomer.parse("7523169263")
iex> to_string(id)
"7523169263"
iex> byte_size(to_string(id))
10
```

### 4. Normalize before storing

```elixir
iex> alias PublicProjects.BulgariaEdinenGrazhdanskiNomer
iex> BulgariaEdinenGrazhdanskiNomer.compact("7523169263")
"7523169263"
```

### 5. Check many values at once

```elixir
iex> alias PublicProjects.BulgariaEdinenGrazhdanskiNomer
iex> Enum.split_with(["7523169263", "§523169263", ""], &BulgariaEdinenGrazhdanskiNomer.valid?/1)
{["7523169263"], ["§523169263", ""]}
```

### 6. Catch an invalid value

```elixir
iex> alias PublicProjects.BulgariaEdinenGrazhdanskiNomer
iex> BulgariaEdinenGrazhdanskiNomer.parse("§523169263")
{:error, :characters}
iex> BulgariaEdinenGrazhdanskiNomer.parse!("§523169263")
** (PublicProjects.BulgariaEdinenGrazhdanskiNomer.Error) characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `7523169263` | `:ok` |
| `8032056031` | `:ok` |
| `8032056032` | `{:error, :checksum}` |
| `8013326031` | `{:error, :date}` |
| `803205603` | `{:error, :length}` |
| `803205603x` | `{:error, :characters}` |
| `9921010012` | `:ok` |
| `0042290016` | `:ok` |
| `7501010010` | `:ok` |
| `0022290016` | `{:error, :date}` |
| `7523169264` | `{:error, :checksum}` |
| `§523169263` | `{:error, :characters}` |

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Validation rules

Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `803205603x` |
| `:length` | too few or too many characters once separators are removed | `803205603` |
| `:date` | the embedded date of birth is not a real calendar date | `8013326031` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8032056032` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a value: `:ok`, or `{:error, kind}` naming the rule it broke. |
| `valid?(value)` | Check a value when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `parse(value)` | `{:ok, %PublicProjects.BulgariaEdinenGrazhdanskiNomer{value: compact}}` or `{:error, kind}`. |
| `parse!(value)` | The validated `%PublicProjects.BulgariaEdinenGrazhdanskiNomer{}`, or raises `PublicProjects.BulgariaEdinenGrazhdanskiNomer.Error`. |
| `describe(kind)` | The fixed description of an error kind; it never contains any part of the input. |
| `%PublicProjects.BulgariaEdinenGrazhdanskiNomer{}` | A validated value in its compact form; `to_string/1` gives the compact form; two spellings of one identifier give equal structs. |
| `PublicProjects.BulgariaEdinenGrazhdanskiNomer.Error` | The exception raised by `parse!/1`; its `:kind` field is the rule broken. |
| kinds | `:characters`, `:length`, `:checksum`, `:date`, `:structure`. |

Every public function accepts any binary and never raises for one (except `parse!/1`, on purpose); a non-binary argument is a `FunctionClauseError`. Full documentation is in the module's `@doc` attributes (`h PublicProjects.BulgariaEdinenGrazhdanskiNomer` in IEx).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the `@doc` documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiles with `--warnings-as-errors` and is `mix format` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `bulgaria-edinen-grazhdanski-nomer` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
mix test                          # unit tests, doctests, worked examples and the README examples
mix compile --warnings-as-errors
mix format --check-formatted
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).

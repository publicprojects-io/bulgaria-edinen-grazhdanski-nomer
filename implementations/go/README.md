# bulgaria-edinen-grazhdanski-nomer-with-go

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust): same rules, same results.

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

```sh
go get github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/implementations/go
```

The module needs Go 1.22 or later. Import it as `bulgaria_edinen_grazhdanski_nomer "github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
bulgaria_edinen_grazhdanski_nomer.Validate("7523169263") // nil
bulgaria_edinen_grazhdanski_nomer.IsValid("7523169263") // true

// A malformed value fails with the rule it broke.
errors.Is(bulgaria_edinen_grazhdanski_nomer.Validate("§523169263"), bulgaria_edinen_grazhdanski_nomer.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	bulgaria_edinen_grazhdanski_nomer "github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/implementations/go"
)

func main() {
	typed := "7523169263"
	if err := bulgaria_edinen_grazhdanski_nomer.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	bulgaria_edinen_grazhdanski_nomer "github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, bulgaria_edinen_grazhdanski_nomer.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, bulgaria_edinen_grazhdanski_nomer.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, bulgaria_edinen_grazhdanski_nomer.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, bulgaria_edinen_grazhdanski_nomer.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, bulgaria_edinen_grazhdanski_nomer.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(bulgaria_edinen_grazhdanski_nomer.Validate("§523169263")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	bulgaria_edinen_grazhdanski_nomer "github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/implementations/go"
)

func main() {
	id, err := bulgaria_edinen_grazhdanski_nomer.Parse("7523169263")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 7523169263
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	bulgaria_edinen_grazhdanski_nomer "github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/implementations/go"
)

func main() {
	fmt.Println(bulgaria_edinen_grazhdanski_nomer.Compact("7523169263"))
	// Output:
	// 7523169263
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	bulgaria_edinen_grazhdanski_nomer "github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/implementations/go"
)

func main() {
	inputs := []string{"7523169263", "§523169263", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if bulgaria_edinen_grazhdanski_nomer.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	bulgaria_edinen_grazhdanski_nomer "github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/implementations/go"
)

func main() {
	_, err := bulgaria_edinen_grazhdanski_nomer.Parse("§523169263")
	var kind bulgaria_edinen_grazhdanski_nomer.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == bulgaria_edinen_grazhdanski_nomer.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `7523169263` | `nil` |
| `8032056031` | `nil` |
| `8032056032` | `bulgaria_edinen_grazhdanski_nomer.Checksum` |
| `8013326031` | `bulgaria_edinen_grazhdanski_nomer.Date` |
| `803205603` | `bulgaria_edinen_grazhdanski_nomer.Length` |
| `803205603x` | `bulgaria_edinen_grazhdanski_nomer.Characters` |
| `9921010012` | `nil` |
| `0042290016` | `nil` |
| `7501010010` | `nil` |
| `0022290016` | `bulgaria_edinen_grazhdanski_nomer.Date` |
| `7523169264` | `bulgaria_edinen_grazhdanski_nomer.Checksum` |
| `§523169263` | `bulgaria_edinen_grazhdanski_nomer.Characters` |

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Validation rules

Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `803205603x` |
| `Length` | too few or too many characters once separators are removed | `803205603` |
| `Date` | the embedded date of birth is not a real calendar date | `8013326031` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8032056032` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `BulgariaEdinenGrazhdanskiNomer` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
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
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).

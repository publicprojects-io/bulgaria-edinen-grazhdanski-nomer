# bulgaria-edinen-grazhdanski-nomer-with-swift

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust): same rules, same results.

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

Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsBulgariaEdinenGrazhdanskiNomer", package: "bulgaria-edinen-grazhdanski-nomer-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsBulgariaEdinenGrazhdanskiNomer`; the module is named `PublicProjectsBulgariaEdinenGrazhdanskiNomer` and the type `BulgariaEdinenGrazhdanskiNomer`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsBulgariaEdinenGrazhdanskiNomer

// A well-formed value passes.
BulgariaEdinenGrazhdanskiNomer.validate("7523169263") // nil
BulgariaEdinenGrazhdanskiNomer.isValid("7523169263") // true

// A malformed value fails with the rule it broke.
BulgariaEdinenGrazhdanskiNomer.validate("§523169263") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsBulgariaEdinenGrazhdanskiNomer

let typed = "7523169263"
if BulgariaEdinenGrazhdanskiNomer.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsBulgariaEdinenGrazhdanskiNomer

func message(_ error: ErrorKind) -> String {
    switch error {
    case .characters:
        return "This number contains characters that are not allowed."
    case .length:
        return "This number has the wrong number of characters."
    case .checksum:
        return "This number looks mistyped: its check digit does not match."
    case .date:
        return "The date of birth in this number is not a real date."
    case .structure:
        return "This number does not follow the issuing rules."
    }
}

if let error = BulgariaEdinenGrazhdanskiNomer.validate("§523169263") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsBulgariaEdinenGrazhdanskiNomer

let id = try BulgariaEdinenGrazhdanskiNomer.parse("7523169263")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 7523169263
// stored 10 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsBulgariaEdinenGrazhdanskiNomer

print(BulgariaEdinenGrazhdanskiNomer.compact("7523169263"))
// Prints:
// 7523169263
```

### 5. Check many values at once

```swift
import PublicProjectsBulgariaEdinenGrazhdanskiNomer

let inputs = ["7523169263", "§523169263", ""]
let accepted = inputs.filter { BulgariaEdinenGrazhdanskiNomer.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsBulgariaEdinenGrazhdanskiNomer

do {
    _ = try BulgariaEdinenGrazhdanskiNomer.parse("§523169263")
} catch {
    print(error as? ErrorKind == .characters)
    print(error)
}
// Prints:
// true
// characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `7523169263` | `nil` |
| `8032056031` | `nil` |
| `8032056032` | `.checksum` |
| `8013326031` | `.date` |
| `803205603` | `.length` |
| `803205603x` | `.characters` |
| `9921010012` | `nil` |
| `0042290016` | `nil` |
| `7501010010` | `nil` |
| `0022290016` | `.date` |
| `7523169264` | `.checksum` |
| `§523169263` | `.characters` |

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Validation rules

Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `803205603x` |
| `.length` | too few or too many characters once separators are removed | `803205603` |
| `.date` | the embedded date of birth is not a real calendar date | `8013326031` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8032056032` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BulgariaEdinenGrazhdanskiNomer.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `BulgariaEdinenGrazhdanskiNomer.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `BulgariaEdinenGrazhdanskiNomer.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `BulgariaEdinenGrazhdanskiNomer.parse(_ value: String) throws -> BulgariaEdinenGrazhdanskiNomer` | Validate and keep the value; throws the `ErrorKind`. |
| `BulgariaEdinenGrazhdanskiNomer.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `BulgariaEdinenGrazhdanskiNomer` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
| `ErrorKind` | `.characters`, `.length`, `.checksum`, `.date`, `.structure`; an `Error`, `CaseIterable` and `Sendable` enum whose `rawValue` is the Rust variant name and whose `description` is the fixed message. |

Every function is total over strings: none traps or throws anything but an `ErrorKind`. Full documentation is in the Swift doc comments (Quick Help, DocC).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Swift doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Builds with `-warnings-as-errors`; no Foundation, no dependencies.
- **Bytes, not grapheme clusters.** Rules run on the UTF-8 bytes of the string, exactly as the Rust crate's do, so canonical equivalence and grapheme clustering never change a result; equality, hashing and ordering of values compare bytes too.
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
swift build -Xswiftc -warnings-as-errors
swift test   # unit tests, worked examples and the README examples
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).

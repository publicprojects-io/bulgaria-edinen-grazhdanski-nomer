# PublicProjects.BulgariaEdinenGrazhdanskiNomer

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust): same rules, same results.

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
dotnet add package PublicProjects.BulgariaEdinenGrazhdanskiNomer
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
BulgariaEdinenGrazhdanskiNomer.Validate("7523169263"); // null
BulgariaEdinenGrazhdanskiNomer.IsValid("7523169263"); // true

// A malformed value fails with the rule it broke.
BulgariaEdinenGrazhdanskiNomer.Validate("\u00a7523169263"); // BulgariaEdinenGrazhdanskiNomerError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "7523169263";
if (BulgariaEdinenGrazhdanskiNomer.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(BulgariaEdinenGrazhdanskiNomer.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(BulgariaEdinenGrazhdanskiNomerError error) => error switch
{
        BulgariaEdinenGrazhdanskiNomerError.Characters => "This number contains characters that are not allowed.",
        BulgariaEdinenGrazhdanskiNomerError.Length => "This number has the wrong number of characters.",
        BulgariaEdinenGrazhdanskiNomerError.Checksum => "This number looks mistyped: its check digit does not match.",
        BulgariaEdinenGrazhdanskiNomerError.Date => "The date of birth in this number is not a real date.",
        BulgariaEdinenGrazhdanskiNomerError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = BulgariaEdinenGrazhdanskiNomer.Validate("\u00a7523169263");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(BulgariaEdinenGrazhdanskiNomer id) => $"stored {id.Value.Length} characters";

var id = BulgariaEdinenGrazhdanskiNomer.Parse("7523169263");
Assert.Equal("7523169263", id.Value);
Assert.Equal("stored 10 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("7523169263", BulgariaEdinenGrazhdanskiNomer.Compact("7523169263"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["7523169263", "\u00a7523169263", ""];
var accepted = inputs.Where(BulgariaEdinenGrazhdanskiNomer.IsValid).ToArray();
Assert.Equal(new[] { "7523169263" }, accepted);

var problems = inputs.Select(BulgariaEdinenGrazhdanskiNomer.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<BulgariaEdinenGrazhdanskiNomerException>(() => BulgariaEdinenGrazhdanskiNomer.Parse("\u00a7523169263"));
Assert.Equal(BulgariaEdinenGrazhdanskiNomerError.Characters, thrown.Error);
Assert.False(BulgariaEdinenGrazhdanskiNomer.TryParse("\u00a7523169263", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `7523169263` | `null` |
| `8032056031` | `null` |
| `8032056032` | `BulgariaEdinenGrazhdanskiNomerError.Checksum` |
| `8013326031` | `BulgariaEdinenGrazhdanskiNomerError.Date` |
| `803205603` | `BulgariaEdinenGrazhdanskiNomerError.Length` |
| `803205603x` | `BulgariaEdinenGrazhdanskiNomerError.Characters` |
| `9921010012` | `null` |
| `0042290016` | `null` |
| `7501010010` | `null` |
| `0022290016` | `BulgariaEdinenGrazhdanskiNomerError.Date` |
| `7523169264` | `BulgariaEdinenGrazhdanskiNomerError.Checksum` |
| `§523169263` | `BulgariaEdinenGrazhdanskiNomerError.Characters` |

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Validation rules

Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BulgariaEdinenGrazhdanskiNomerError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `803205603x` |
| `BulgariaEdinenGrazhdanskiNomerError.Length` | too few or too many characters once separators are removed | `803205603` |
| `BulgariaEdinenGrazhdanskiNomerError.Date` | the embedded date of birth is not a real calendar date | `8013326031` |
| `BulgariaEdinenGrazhdanskiNomerError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8032056032` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BulgariaEdinenGrazhdanskiNomer.Validate(string) : BulgariaEdinenGrazhdanskiNomerError?` | Check a value; on failure, name the rule it broke. |
| `BulgariaEdinenGrazhdanskiNomer.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `BulgariaEdinenGrazhdanskiNomer.Compact(string) : string` | The normalized form that is validated and stored. |
| `BulgariaEdinenGrazhdanskiNomer` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `BulgariaEdinenGrazhdanskiNomerError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `BulgariaEdinenGrazhdanskiNomer.Describe(BulgariaEdinenGrazhdanskiNomerError) : string` | A fixed description of each error kind. |
| `BulgariaEdinenGrazhdanskiNomerException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).

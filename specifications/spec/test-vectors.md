---
title: "Test vectors: Uniform Civil Number (EGN) (Bulgaria)"
identifier: bulgaria-edinen-grazhdanski-nomer
version: 0.1.0
status: accepted
---

# Test vectors: Uniform Civil Number (EGN) (Bulgaria)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `7523169263` | `Ok` | `7523169263` |
| <a id="tv-2"></a>TV-2 | `8032056031` | `Ok` | `8032056031` |
| <a id="tv-3"></a>TV-3 | `8032056032` | `Checksum` | `8032056032` |
| <a id="tv-4"></a>TV-4 | `8013326031` | `Date` | `8013326031` |
| <a id="tv-5"></a>TV-5 | `803205603` | `Length` | `803205603` |
| <a id="tv-6"></a>TV-6 | `803205603x` | `Characters` | `803205603x` |
| <a id="tv-7"></a>TV-7 | `9921010012` | `Ok` | `9921010012` |
| <a id="tv-8"></a>TV-8 | `0042290016` | `Ok` | `0042290016` |
| <a id="tv-9"></a>TV-9 | `7501010010` | `Ok` | `7501010010` |
| <a id="tv-10"></a>TV-10 | `0022290016` | `Date` | `0022290016` |
| <a id="tv-11"></a>TV-11 | `7523169264` | `Checksum` | `7523169264` |
| <a id="tv-12"></a>TV-12 | `§523169263` | `Characters` | `§523169263` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `7523169263` | `7523169263` |

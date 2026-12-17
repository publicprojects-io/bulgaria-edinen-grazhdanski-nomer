## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 10, else report `Length`. This is `check_digits(s, [10])`.
2. **Century and month.** `d = digits_of(s)`, `yy = field(s[0..2])`,
   `month_field = field(s[2..4])`. If `month_field > 40`: century 2000, month
   `month_field - 40`; else if `month_field > 20`: century 1800, month `month_field - 20`;
   else century 1900, month `month_field`.
3. **Date.** `is_calendar_date(century + yy, month, field(s[4..6]))` must hold, else report
   `Date`.
4. **Check digit.** `weighted_sum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) mod 11 mod 10` (a remainder
   of 10 becomes 0) must equal `d[9]`, else report `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                                      # Characters, Length
    d = digits_of(s)
    yy = field(s[0..2])
    month_field = field(s[2..4])
    if month_field > 40:
        century = 2000; month = month_field - 40
    else if month_field > 20:
        century = 1800; month = month_field - 20
    else:
        century = 1900; month = month_field
    if not is_calendar_date(century + yy, month, field(s[4..6])):
        report Date                                            # Date
    check = weighted_sum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) mod 11 mod 10
    if check != d[9]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Month fields 00, 13-20, 33-40 and 53-99 give a month of 0 or above 12 and are `Date`
  (20 itself is read as the 1900s with month 20; 40 as the 1800s with month 20).
- The weights are the powers of 2 modulo 11 (2^1 to 2^9).
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.

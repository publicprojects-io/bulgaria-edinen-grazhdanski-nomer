// ==== bulgaria-edinen-grazhdanski-nomer
// EXAMPLE: "7523169263"
/// Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a
/// three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a
/// remainder of 10 gives 0).
fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), exactly ten (else Length).
    check_digits(s, &[10])?;
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    let d = digits_of(s);
    // Positions 1-2 are the year within the century.
    let yy = field(&s[0..2]);
    // Positions 3-4 are the month plus a century offset.
    let month_field = field(&s[2..4]);
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    let (century, month) = if month_field > 40 {
        (2000, month_field - 40)
    } else if month_field > 20 {
        (1800, month_field - 20)
    } else {
        (1900, month_field)
    };
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if !is_calendar_date(century + yy, month, field(&s[4..6])) {
        return Err(E::Date);
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    let check = weighted_sum(&d, &[2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10;
    // The tenth digit must match; otherwise Checksum.
    if check == d[9] { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_century_months_and_remainder_ten() {
    assert_eq!(validate("9921010012"), Ok(()));
    assert_eq!(validate("0042290016"), Ok(()));
    assert_eq!(validate("7501010010"), Ok(()));
    assert_eq!(validate("0022290016"), Err(E::Date));
    assert_eq!(validate("7523169264"), Err(E::Checksum));
}

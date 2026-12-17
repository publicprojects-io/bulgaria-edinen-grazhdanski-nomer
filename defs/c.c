// ==== bulgaria-edinen-grazhdanski-nomer
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters), exactly ten (else Length).
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    uint32_t d[10];
    digits_of(s, n, d);
    // Positions 1-2 are the year within the century.
    uint32_t yy = field(s, 2);
    // Positions 3-4 are the month plus a century offset.
    uint32_t month_field = field(s + 2, 2);
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    uint32_t century;
    uint32_t month;
    if (month_field > 40) {
        century = 2000;
        month = month_field - 40;
    } else if (month_field > 20) {
        century = 1800;
        month = month_field - 20;
    } else {
        century = 1900;
        month = month_field;
    }
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!is_calendar_date(century + yy, month, field(s + 4, 2))) {
        return E_DATE;
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    uint32_t check = weighted_sum(d, 10, (const uint32_t[]){2, 4, 8, 5, 10, 9, 7, 3, 6}, 9) % 11 % 10;
    // The tenth digit must match; otherwise Checksum.
    return check == d[9] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_century_months_and_remainder_ten(void) {
    expect("9921010012", E_OK);
    expect("0042290016", E_OK);
    expect("7501010010", E_OK);
    expect("0022290016", E_DATE);
    expect("7523169264", E_CHECKSUM);
}

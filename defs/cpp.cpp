// ==== bulgaria-edinen-grazhdanski-nomer
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly ten (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    const auto d = digits_of(s);
    // Positions 1-2 are the year within the century.
    const long long yy = field(s.substr(0, 2));
    // Positions 3-4 are the month plus a century offset.
    const long long month_field = field(s.substr(2, 2));
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    long long century = 1900;
    long long month = month_field;
    if (month_field > 40) {
        century = 2000;
        month = month_field - 40;
    } else if (month_field > 20) {
        century = 1800;
        month = month_field - 20;
    }
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!is_calendar_date(century + yy, month, field(s.substr(4, 2)))) {
        return error_kind::date;
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    const long long check = weighted_sum(d, {2, 4, 8, 5, 10, 9, 7, 3, 6}) % 11 % 10;
    // The tenth digit must match; otherwise Checksum.
    if (check == d[9]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_century_months_and_remainder_ten() {
    expect("9921010012", std::nullopt);
    expect("0042290016", std::nullopt);
    expect("7501010010", std::nullopt);
    expect("0022290016", error_kind::date);
    expect("7523169264", error_kind::checksum);
}

// ==== bulgaria-edinen-grazhdanski-nomer
/// The longest compact form a valid value can have.
const max_compact_length: usize = 10;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly ten (else Length).
    if (checkDigits(s, &.{10})) |e| return e;
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    var buf: [10]i64 = undefined;
    const d = digitsOf(s, &buf);
    // Positions 1-2 are the year within the century.
    const yy = field(s[0..2]);
    // Positions 3-4 are the month plus a century offset.
    const month_field = field(s[2..4]);
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    var century: i64 = 1900;
    var month = month_field;
    if (month_field > 40) {
        century = 2000;
        month = month_field - 40;
    } else if (month_field > 20) {
        century = 1800;
        month = month_field - 20;
    }
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!isCalendarDate(century + yy, month, field(s[4..6]))) return .date;
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    const check = @mod(@mod(weightedSum(d, &.{ 2, 4, 8, 5, 10, 9, 7, 3, 6 }), 11), 10);
    // The tenth digit must match; otherwise Checksum.
    if (check == d[9]) return null;
    return .checksum;
}
// TESTS
test "checks_century_months_and_remainder_ten" {
    try expect("9921010012", null);
    try expect("0042290016", null);
    try expect("7501010010", null);
    try expect("0022290016", .date);
    try expect("7523169264", .checksum);
}

// ==== bulgaria-edinen-grazhdanski-nomer
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS), exactly ten (else LENGTH).
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    int[] d = digitsOf(s);
    // Positions 1-2 are the year within the century.
    int yy = field(s.substring(0, 2));
    // Positions 3-4 are the month plus a century offset.
    int monthField = field(s.substring(2, 4));
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    int century;
    int month;
    if (monthField > 40) {
        century = 2000;
        month = monthField - 40;
    } else if (monthField > 20) {
        century = 1800;
        month = monthField - 20;
    } else {
        century = 1900;
        month = monthField;
    }
    // Positions 5-6 are the day; the full date must exist in that year (else DATE).
    if (!isCalendarDate(century + yy, month, field(s.substring(4, 6)))) {
        return ErrorKind.DATE;
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    int check = weightedSum(d, new int[] {2, 4, 8, 5, 10, 9, 7, 3, 6}) % 11 % 10;
    // The tenth digit must match; otherwise CHECKSUM.
    return check == d[9] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksCenturyMonthsAndRemainderTen() {
    expect("9921010012", null);
    expect("0042290016", null);
    expect("7501010010", null);
    expect("0022290016", ErrorKind.DATE);
    expect("7523169264", ErrorKind.CHECKSUM);
}

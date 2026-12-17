// ==== bulgaria-edinen-grazhdanski-nomer
function validateCompact(s) {
    // Only digits (else Characters), exactly ten (else Length).
    const e = checkDigits(s, [10]);
    if (e) return e;
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    const d = digitsOf(s);
    // Positions 1-2 are the year within the century.
    const yy = field(s.slice(0, 2));
    // Positions 3-4 are the month plus a century offset.
    const monthField = field(s.slice(2, 4));
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    let century;
    let month;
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
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!isCalendarDate(century + yy, month, field(s.slice(4, 6)))) return "Date";
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    const check = (weightedSum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11) % 10;
    // The tenth digit must match; otherwise Checksum.
    return check === d[9] ? null : "Checksum";
}
// TESTS
test("checks century months and remainder ten", () => {
    assert.deepEqual(validate("9921010012"), { valid: true });
    assert.deepEqual(validate("0042290016"), { valid: true });
    assert.deepEqual(validate("7501010010"), { valid: true });
    assert.deepEqual(validate("0022290016"), { valid: false, error: "Date" });
    assert.deepEqual(validate("7523169264"), { valid: false, error: "Checksum" });
});

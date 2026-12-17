// ==== bulgaria-edinen-grazhdanski-nomer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    var d = DigitsOf(s);
    // Positions 1-2 are the year within the century.
    var yy = Field(s[0..2]);
    // Positions 3-4 are the month plus a century offset.
    var monthField = Field(s[2..4]);
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    var (century, month) = monthField > 40
        ? (2000, monthField - 40)
        : monthField > 20
            ? (1800, monthField - 20)
            : (1900, monthField);
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!IsCalendarDate(century + yy, month, Field(s[4..6])))
    {
        return E.Date;
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    var check = WeightedSum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10;
    // The tenth digit must match; otherwise Checksum.
    return check == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks century months and remainder ten.</summary>
[Fact]
public void ChecksCenturyMonthsAndRemainderTen()
{
    Assert.Null(Id.Validate("9921010012"));
    Assert.Null(Id.Validate("0042290016"));
    Assert.Null(Id.Validate("7501010010"));
    Assert.Equal(E.Date, Id.Validate("0022290016"));
    Assert.Equal(E.Checksum, Id.Validate("7523169264"));
}

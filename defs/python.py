# ==== bulgaria-edinen-grazhdanski-nomer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Digit values: d[0:6] date, d[6:9] serial (d[8] even for men, odd for women), d[9] check.
    d = _digits_of(s)
    # Positions 1-2 are the year within the century.
    yy = _field(s[0:2])
    # Positions 3-4 are the month plus a century offset.
    month_field = _field(s[2:4])
    # 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    # offset gives the real month; out-of-range values are caught by the date check below.
    if month_field > 40:
        century, month = 2000, month_field - 40
    elif month_field > 20:
        century, month = 1800, month_field - 20
    else:
        century, month = 1900, month_field
    # Positions 5-6 are the day; the full date must exist in that year (else Date).
    if not _is_calendar_date(century + yy, month, _field(s[4:6])):
        return ErrorKind.DATE
    # Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    # modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    # written as 0 (the extra modulo 10 does exactly that).
    check = _weighted_sum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10
    # The tenth digit must match; otherwise Checksum.
    return None if check == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_checks_century_months_and_remainder_ten() -> None:
    expect("9921010012", None)
    expect("0042290016", None)
    expect("7501010010", None)
    expect("0022290016", ErrorKind.DATE)
    expect("7523169264", ErrorKind.CHECKSUM)

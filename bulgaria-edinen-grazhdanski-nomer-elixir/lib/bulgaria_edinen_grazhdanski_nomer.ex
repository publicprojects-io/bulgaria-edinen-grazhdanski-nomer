defmodule PublicProjects.BulgariaEdinenGrazhdanskiNomer do
  @moduledoc ~S"""
  Validates the Uniform Civil Number (EGN) of Bulgaria (Единен граждански номер (ЕГН) / Edinen
  grazhdanski nomer (EGN)).

  Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset
  of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a
  gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.

  Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a
  three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder
  of 10 gives 0).

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:date`: the embedded date of birth is not a real calendar date.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.validate("7523169263")
      :ok
      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.validate("§523169263")
      {:error, :characters}
      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.compact("7523169263")
      "7523169263"

  This module is the Elixir twin of the Rust crate `bulgaria-edinen-grazhdanski-nomer`: same
  rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Uniform Civil Number (EGN) (Bulgaria) that has passed `validate/1`, held in its compact form.
  Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal structs.
  """
  @type t :: %__MODULE__{value: String.t()}

  @typedoc """
  Why an identifier failed validation: which rule it broke. The kinds are the same in every
  identifier package of this family, and match the Rust crates' `Error` variants:

  * `:characters`: Characters that cannot appear in this identifier. For this identifier: a
    character outside the identifier's alphabet, such as a letter where only digits belong, a
    lower-case letter, or a symbol.
  * `:length`: The wrong number of characters. For this identifier: too few or too many characters
    once separators are removed.
  * `:checksum`: The check digit or check letter does not match. For this identifier: the check
    digit or check letter does not match the rest of the number, which usually means a typing
    mistake.
  * `:date`: An embedded date of birth that is not a real calendar date. For this identifier: the
    embedded date of birth is not a real calendar date.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). Never reported by this identifier; it exists so that every identifier
    package has the same error kinds.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.BulgariaEdinenGrazhdanskiNomer.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.BulgariaEdinenGrazhdanskiNomer.describe(kind)` and never contains any part of
    the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.BulgariaEdinenGrazhdanskiNomer.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.BulgariaEdinenGrazhdanskiNomer.describe(kind)
  end

  @doc ~S"""
  Validates a Uniform Civil Number (EGN) (Bulgaria). The value is first reduced to its compact
  form; the rules then run in order and the first one broken is returned as `{:error, kind}`.
  Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.validate("7523169263")
      :ok
      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.validate("§523169263")
      {:error, :characters}
  """
  @spec validate(String.t()) :: :ok | {:error, kind()}
  def validate(value) when is_binary(value) do
    # Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(compact_unchecked(value))
  end

  @doc ~S"""
  Returns `true` when `validate/1` accepts the identifier.

  ## Examples

      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.valid?("7523169263")
      true
      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier with its separators (space, dot,
  dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
  decides whether a value is acceptable. Applying it twice gives the same result as applying it
  once.

  ## Examples

      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.compact("7523169263")
      "7523169263"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.BulgariaEdinenGrazhdanskiNomer` struct.

  ## Examples

      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.parse("7523169263")
      {:ok, %PublicProjects.BulgariaEdinenGrazhdanskiNomer{value: "7523169263"}}
      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.parse("§523169263")
      {:error, :characters}
  """
  @spec parse(String.t()) :: {:ok, t()} | {:error, kind()}
  def parse(value) when is_binary(value) do
    case validate(value) do
      :ok -> {:ok, %__MODULE__{value: compact_unchecked(value)}}
      {:error, kind} -> {:error, kind}
    end
  end

  @doc ~S"""
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.BulgariaEdinenGrazhdanskiNomer.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.BulgariaEdinenGrazhdanskiNomer.parse!("7523169263"))
      "7523169263"
      iex> PublicProjects.BulgariaEdinenGrazhdanskiNomer.parse!("§523169263")
      ** (PublicProjects.BulgariaEdinenGrazhdanskiNomer.Error) characters that cannot appear in this identifier
  """
  @spec parse!(String.t()) :: t()
  def parse!(value) when is_binary(value) do
    case parse(value) do
      {:ok, id} -> id
      {:error, kind} -> raise Error, kind: kind
    end
  end

  defimpl String.Chars do
    def to_string(%{value: value}), do: value
  end

  # -------------------------------------------------------------------------------------------
  # The validator. It receives the compact form and applies the scheme's rules in order,
  # returning the first rule broken as {:error, kind}, or :ok when every rule passes. It
  # returns exactly what the Rust crate's validator returns for the same input.

  defp validate_compact(s) do
    # Only digits (else Characters), exactly ten (else Length).
    with :ok <- check_digits(s, [10]) do
      # Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
      d = digits_of(s)
      # Positions 1-2 are the year within the century.
      yy = field(binary_part(s, 0, 2))
      # Positions 3-4 are the month plus a century offset.
      month_field = field(binary_part(s, 2, 2))
      # 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
      # offset gives the real month; out-of-range values are caught by the date check below.
      {century, month} =
        cond do
          month_field > 40 -> {2000, month_field - 40}
          month_field > 20 -> {1800, month_field - 20}
          true -> {1900, month_field}
        end

      # Positions 5-6 are the day; the full date must exist in that year (else Date).
      if not is_calendar_date(century + yy, month, field(binary_part(s, 4, 2))) do
        {:error, :date}
      else
        # Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
        # modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
        # written as 0 (the extra modulo 10 does exactly that).
        check = rem(rem(weighted_sum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]), 11), 10)
        # The tenth digit must match; otherwise Checksum.
        if check == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
      end
    end
  end

  # Removes separators; see compact/1.
  defp compact_unchecked(value) do
    strip_separators(value)
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

  # The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
  # The separators are ASCII, so working on bytes leaves every multi-byte character intact.
  defp strip_separators(value) do
    for <<b <- value>>, b not in [?\s, ?., ?-, ?/], into: "", do: <<b>>
  end

  # True when `s` is non-empty and every byte is an ASCII digit.
  defp is_digits(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9))
  end

  # Every byte a digit (else :characters), and one of the allowed lengths (else :length).
  defp check_digits(s, lengths) do
    cond do
      not is_digits(s) -> {:error, :characters}
      byte_size(s) not in lengths -> {:error, :length}
      true -> :ok
    end
  end

  # The value of each byte of an all-digit string, as a list.
  defp digits_of(s) do
    for <<b <- s>>, do: rem(b + 208, 256)
  end

  # The decimal value of an all-digit string; long input saturates at 2^64 - 1, as Rust's u64.
  defp number(s) do
    for <<b <- s>>, reduce: 0 do
      n -> min(n * 10 + rem(b + 208, 256), 18_446_744_073_709_551_615)
    end
  end

  # The decimal value of a short all-digit field (a day, a month, a year); saturates at 2^32 - 1.
  defp field(s) do
    min(number(s), 4_294_967_295)
  end

  # The sum of each digit times its weight, over as many digits as there are weights.
  defp weighted_sum(digits, weights) do
    digits |> Enum.zip(weights) |> Enum.map(fn {d, w} -> d * w end) |> Enum.sum()
  end

  # True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
  defp is_calendar_date(year, month, day) do
    leap = (rem(year, 4) == 0 and rem(year, 100) != 0) or rem(year, 400) == 0

    last =
      case month do
        m when m in [1, 3, 5, 7, 8, 10, 12] -> 31
        m when m in [4, 6, 9, 11] -> 30
        2 -> if leap, do: 29, else: 28
        _ -> 0
      end

    day >= 1 and day <= last
  end
end

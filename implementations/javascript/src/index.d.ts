/**
 * # Uniform Civil Number (EGN) — Bulgaria
 *
 * Validate the Uniform Civil Number (EGN) of Bulgaria (Единен граждански номер (ЕГН) / Edinen
 * grazhdanski nomer (EGN)).
 *
 * Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset
 * of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a
 * gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.
 *
 * **Where to find it:** Bulgarian national identity card (Лична карта), passport, driving licence,
 * and birth certificate.
 *
 * | | |
 * |---|---|
 * | Country | Bulgaria (България), ISO 3166 code `BG` |
 * | Identifier | Uniform Civil Number (EGN) |
 * | Native name | Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * 10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order
 * (ninth digit even for boy, odd for girl), and the tenth is a check digit.
 *
 * ## Validation rules
 *
 * Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a
 * three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder
 * of 10 gives 0).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Date"`: the embedded date of birth is not a real calendar date.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, BulgariaEdinenGrazhdanskiNomer } from "@publicprojects/bulgaria-edinen-grazhdanski-nomer-with-javascript";
 *
 * validate("7523169263"); // { valid: true }
 * BulgariaEdinenGrazhdanskiNomer.parse("7523169263").value; // "7523169263"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `bulgaria-edinen-grazhdanski-nomer`: same
 * rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/** The result of {@link validate}: valid, or invalid with the first rule broken. */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. It never contains any part of the input.
 */
export declare const ERROR_MESSAGES: {
    readonly Characters: "characters that cannot appear in this identifier";
    readonly Length: "the wrong number of characters";
    readonly Checksum: "the check digit or check letter does not match";
    readonly Date: "an embedded date that is not a real calendar date";
    readonly Structure: "a structural rule of the scheme is broken";
};

/**
 * Thrown by {@link BulgariaEdinenGrazhdanskiNomer.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 */
export declare class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;
    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind);
}

/**
 * Validates a Uniform Civil Number (EGN) (Bulgaria): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("7523169263"); // { valid: true }
 * validate("§523169263"); // { valid: false, error: "Characters" }
 * ```
 */
export declare function validate(value: string): ValidationResult;

/**
 * True when {@link validate} accepts the identifier.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 */
export declare function isValid(value: string): boolean;

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("7523169263"); // "7523169263"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Uniform Civil Number (EGN) (Bulgaria) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link BulgariaEdinenGrazhdanskiNomer.parse} or {@link BulgariaEdinenGrazhdanskiNomer.tryParse}.
 */
export declare class BulgariaEdinenGrazhdanskiNomer {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): BulgariaEdinenGrazhdanskiNomer;
    /**
     * Like {@link BulgariaEdinenGrazhdanskiNomer.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): BulgariaEdinenGrazhdanskiNomer | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}

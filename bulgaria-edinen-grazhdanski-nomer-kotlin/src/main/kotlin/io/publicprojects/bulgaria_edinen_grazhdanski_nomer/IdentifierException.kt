package io.publicprojects.bulgaria_edinen_grazhdanski_nomer

/**
 * Thrown by [BulgariaEdinenGrazhdanskiNomer.parse] for a value that [BulgariaEdinenGrazhdanskiNomer.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)

<?php

declare(strict_types=1);

namespace PublicProjects\BulgariaEdinenGrazhdanskiNomer\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\ErrorKind;
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\IdentifierException;
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\BulgariaEdinenGrazhdanskiNomer;

final class BulgariaEdinenGrazhdanskiNomerTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['7523169263', null],
            ['8032056031', null],
            ['8032056032', ErrorKind::Checksum],
            ['8013326031', ErrorKind::Date],
            ['803205603', ErrorKind::Length],
            ['803205603x', ErrorKind::Characters],
            ['9921010012', null],
            ['0042290016', null],
            ['7501010010', null],
            ['0022290016', ErrorKind::Date],
            ['7523169264', ErrorKind::Checksum],
            ['§523169263', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, BulgariaEdinenGrazhdanskiNomer::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('7523169263', null);
        self::assertTrue(BulgariaEdinenGrazhdanskiNomer::isValid('7523169263'));
        $id = BulgariaEdinenGrazhdanskiNomer::parse('7523169263');
        self::assertSame(BulgariaEdinenGrazhdanskiNomer::compact('7523169263'), $id->value());
        self::assertSame('7523169263', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = BulgariaEdinenGrazhdanskiNomer::tryParse('7523169263');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(BulgariaEdinenGrazhdanskiNomer::parse(BulgariaEdinenGrazhdanskiNomer::compact('7523169263'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"7523169263"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, BulgariaEdinenGrazhdanskiNomer::isValid($value));
        if ($expected === null) {
            self::assertSame(BulgariaEdinenGrazhdanskiNomer::compact($value), BulgariaEdinenGrazhdanskiNomer::parse($value)->value());
        } else {
            try {
                BulgariaEdinenGrazhdanskiNomer::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(BulgariaEdinenGrazhdanskiNomer::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = BulgariaEdinenGrazhdanskiNomer::compact($value);
        self::assertSame($once, BulgariaEdinenGrazhdanskiNomer::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '7523169263', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = BulgariaEdinenGrazhdanskiNomer::validate($value);
            self::assertSame($result === null, BulgariaEdinenGrazhdanskiNomer::isValid($value));
            $once = BulgariaEdinenGrazhdanskiNomer::compact($value);
            self::assertSame($once, BulgariaEdinenGrazhdanskiNomer::compact($once));
            self::assertSame($result, BulgariaEdinenGrazhdanskiNomer::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§523169263', ErrorKind::Characters);
        try {
            BulgariaEdinenGrazhdanskiNomer::parse('§523169263');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testChecksCenturyMonthsAndRemainderTen(): void
    {
        $this->expect('9921010012', null);
        $this->expect('0042290016', null);
        $this->expect('7501010010', null);
        $this->expect('0022290016', ErrorKind::Date);
        $this->expect('7523169264', ErrorKind::Checksum);
    }
}

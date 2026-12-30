/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC:  %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC: %run %run_opt %output %run_utest_opt

// Regression tests for issue 2826: a pattern containing an embedded NUL byte
// must be compiled in full (length-based), never silently truncated at the
// NUL byte (previously compiled as its NUL-prefix via PCRE2_ZERO_TERMINATED).

import std.regex.*

@Test
public class RegexNulPatternTest {
    // Embedded-NUL pattern with tail anchor must be enforced exactly;
    // a truncated prefix would wrongly accept "allow_123_evil".
    @TestCase
    func nulPatternIsFullyHonored(): Unit {
        let re = Regex("^allow_[0-9]+\u{0}_strict$")
        @Expect(re.matches("allow_123_evil"), false)
        @Expect(re.matches("allow_123"), false)
        @Expect(re.matches("xxallow_123_evil"), false)
        @Expect(re.matches("allow_123\u{0}_strict"), true)
    }

    // A leading-NUL pattern must not degrade to an empty (always-matching) pattern.
    @TestCase
    func leadingNulPatternMatchesOnlyExact(): Unit {
        let re = Regex("\u{0}B")
        @Expect(re.matches("X"), false)
        @Expect(re.matches(""), false)
        @Expect(re.matches("B"), false)
        @Expect(re.matches("\u{0}B"), true)
    }

    // NUL in the middle is a literal, not a terminator and not ignorable:
    // truncation would yield "X" (matches "Xzzz"), ignoring NUL would yield "XY".
    @TestCase
    func nulIsLiteralInPattern(): Unit {
        let re = Regex("X\u{0}Y")
        @Expect(re.matches("X"), false)
        @Expect(re.matches("Xzzz"), false)
        @Expect(re.matches("XY"), false)
        @Expect(re.matches("Y"), false)
        @Expect(re.matches("X\u{0}Y"), true)
    }

    // string() must stay consistent with the actually compiled pattern.
    @TestCase
    func stringRoundTripKeepsNul(): Unit {
        let re = Regex("a\u{0}b")
        @Expect(re.string(), "a\u{0}b")
    }

    // Multi-byte UTF-8 around a NUL byte: guards the byte-length semantics.
    @TestCase
    func multiBytePatternWithNul(): Unit {
        let re = Regex("中文\u{0}end$")
        @Expect(re.matches("中文\u{0}end"), true)
        @Expect(re.matches("中文"), false)
        @Expect(re.matches("中end"), false)
    }

    // Flags combination must keep the full-pattern behavior.
    @TestCase
    func nulPatternWithFlags(): Unit {
        let re = Regex("^A\u{0}B$", [RegexFlag.IgnoreCase])
        @Expect(re.matches("a\u{0}b"), true)
        @Expect(re.matches("AB"), false)
    }
}

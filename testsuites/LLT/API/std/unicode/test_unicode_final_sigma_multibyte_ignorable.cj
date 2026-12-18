/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f --test
// EXEC: %run %run_opt %n.%suffix %run_args

import std.unicode.*

// Regression for issue #1458: final-sigma backward scan skipped case-ignorable
// characters with `i -= prevNum` (the byte length of the ignorable character
// itself) instead of stepping back to the lead byte of the preceding character.
// With an ignorable character whose byte length differs from the preceding
// character's, the scan either skipped the preceding character (wrong final
// sigma decision, e.g. "A\u{0301}Σ" -> "a\u{0301}σ" instead of "a\u{0301}ς")
// or landed on a UTF-8 continuation byte and threw IllegalArgumentException
// (e.g. "Ἀ\u{0301}Σ"). Correct behavior follows the Unicode Final_Sigma rule
// (skip {Case_Ignorable}*, then require {Cased} before, no {Cased} after),
// matching Java/Python/ICU.

@Test
class UnicodeFinalSigmaMultiByteIgnorableTest {
    // The original crash PoC: U+1F08 (3 bytes) + U+0301 (2 bytes) + Σ —
    // before the fix this threw IllegalArgumentException (continuation byte
    // at index 1) inside isNeedChange during toCaseInternal.
    @TestCase
    func crashPocRegression(): Unit {
        @Expect("Ἀ\u{0301}Σ".toLower(), "ἀ\u{0301}ς")
        // Same crash pattern with U+0345 (COMBINING GREEK YPOGEGRAMMENI,
        // a Case_Ignorable Mn, 2 bytes) after a 3-byte cased letter
        @Expect("Ἀ\u{0345}Σ".toLower(), "ἀ\u{0345}ς")
    }

    // Silent misclassification before the fix: the backward step skipped the
    // preceding cased character, so Σ was wrongly kept as σ.
    @TestCase
    func missingFinalSigmaCases(): Unit {
        // 1-byte cased letter + 2-byte ignorable: skipped 'A', wrongly σ
        @Expect("A\u{0301}Σ".toLower(), "a\u{0301}ς")
        // 1-byte cased + 2-byte ignorable U+0345
        @Expect("a\u{0345}Σ".toLower(), "a\u{0345}ς")
        // 2-byte cased Α + 2-byte ignorable U+0345 (equal length, was correct
        // by accident — keeps ς after the fix)
        @Expect("Α\u{0345}Σ".toLower(), "α\u{0345}ς")
        // 1-byte cased + 3-byte ignorable U+08E3: stepped out of range, wrongly σ
        @Expect("A\u{08E3}Σ".toLower(), "a\u{08E3}ς")
        // multiple consecutive ignorable characters (2 bytes each)
        @Expect("A\u{0301}\u{0345}Σ".toLower(), "a\u{0301}\u{0345}ς")
        // multiple consecutive ignorable characters of different lengths
        @Expect("A\u{0301}\u{08E3}Σ".toLower(), "a\u{0301}\u{08E3}ς")
    }

    // No cased character before Σ (only ignorables or nothing) → plain σ
    @TestCase
    func noFinalSigmaCases(): Unit {
        @Expect("'Σ".toLower(), "'σ")
        @Expect(".\u{0345}Σ".toLower(), ".\u{0345}σ")
        @Expect("Σ".toLower(), "σ")
        @Expect("\u{0301}Σ".toLower(), "\u{0301}σ")
        // cased after Σ (through ignorables) → not final
        @Expect("A\u{0301}ΣB".toLower(), "a\u{0301}σb")
        // first Σ is followed by cased Σ → σ; last Σ preceded by cased → ς
        @Expect("ΣΣ".toLower(), "σς")
    }

    // Equal-length backward steps happened to be correct before the fix;
    // must stay correct after the fix.
    @TestCase
    func equalLengthRegression(): Unit {
        @Expect("ἈΣ".toLower(), "ἀς")
        @Expect("A'Σ".toLower(), "a'ς")
        @Expect("A.Σ".toLower(), "a.ς")
        @Expect("A'.Σ".toLower(), "a'.ς")
        // non-sigma letters unaffected by the fix
        @Expect("φιλοσοφίαΣ".toLower(), "φιλοσοφίας")
    }
}

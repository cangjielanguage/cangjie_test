/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

func probeS(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

@Test
class TestRuneGetPreviousFromUtf8 {
    @TestCase
    func happyPath(): Unit {
        let arr: Array<UInt8> = [72, 101, 108, 108, 111, 231, 136, 177]
        let t7 = Rune.getPreviousFromUtf8(arr, 7)
        @Expect(t7[0] == r'爱' && t7[1] == 3, true)
        let t5 = Rune.getPreviousFromUtf8(arr, 5)
        @Expect(t5[0] == r'o' && t5[1] == 1, true)
        let t8 = Rune.getPreviousFromUtf8(arr, 8)
        @Expect(t8[0] == r'爱' && t8[1] == 3, true)
        let t1 = Rune.getPreviousFromUtf8(arr, 1)
        @Expect(t1[0] == r'H' && t1[1] == 1, true)
    }

    @TestCase
    func errorPaths(): Unit {
        let arr: Array<UInt8> = [72, 101, 108, 108, 111, 231, 136, 177]
        let e0 = probeS({ => let _ = Rune.getPreviousFromUtf8(arr, 0) })
        @Expect(e0.contains("IllegalArgumentException"), true)
        let e9 = probeS({ => let _ = Rune.getPreviousFromUtf8(arr, 9) })
        @Expect(e9.contains("IndexOutOfBoundsException"), true)
        let bad: Array<UInt8> = [255, 65]
        let eb = probeS({ => let _ = Rune.getPreviousFromUtf8(bad, 1) })
        @Expect(eb.contains("IllegalArgumentException"), true)
    }
}

@Test
class TestEndianAndAnnotationKind {
    @TestCase
    func endianPlatform(): Unit {
        let p = Endian.Platform
        var hitBig = false
        var hitLittle = false
        match (p) {
            case Big => hitBig = true
            case Little => hitLittle = true
        }
        @Expect(hitBig != hitLittle, true)
        var bIsBig = false
        match (Endian.Big) {
            case Big => bIsBig = true
            case Little => ()
        }
        @Expect(bIsBig, true)
        var lIsBig = false
        match (Endian.Little) {
            case Big => lIsBig = true
            case Little => ()
        }
        @Expect(lIsBig, false)
    }

    @TestCase
    func annotationKindCtors(): Unit {
        let kinds = [
            AnnotationKind.Type,
            AnnotationKind.Parameter,
            AnnotationKind.Init,
            AnnotationKind.MemberProperty,
            AnnotationKind.MemberFunction,
            AnnotationKind.MemberVariable,
            AnnotationKind.EnumConstructor,
            AnnotationKind.GlobalFunction,
            AnnotationKind.GlobalVariable,
            AnnotationKind.Extension,
        ]
        @Expect(kinds.size, 10)
        var akHit = 0
        match (kinds[0]) {
            case Type => akHit += 1
            case _ => ()
        }
        @Expect(akHit, 1)
    }
}

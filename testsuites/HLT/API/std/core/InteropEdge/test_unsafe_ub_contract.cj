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

func invalidVariant(n: Int64): Array<UInt8> {
    if (n == 1) { return [0xE4u8, 0xB8u8] }
    if (n == 2) { return [0x80u8] }
    if (n == 3) { return [0xC0u8, 0x80u8] }
    if (n == 4) { return [0xEDu8, 0xA0u8, 0x80u8] }
    if (n == 5) { return [0xF4u8, 0x90u8, 0x80u8, 0x80u8] }
    return [0xFFu8]
}

@Test
class TestUnsafeUbContract {
    @TestCase
    func fromUtf8UncheckedInvalidConstructsThenThrowsOnTouch(): Unit {
        for (n in 1..7) {
            let bytes = invalidVariant(n)
            let s = unsafe { String.fromUtf8Unchecked(bytes) }
            @Expect(s.size, bytes.size)
            @AssertThrows[IllegalArgumentException]({ let _ = s.toRuneArray().size })
        }
    }

    @TestCase
    func fromUtf8UncheckedValidBytesWork(): Unit {
        let bytes = "中文OK".toArray()
        unsafe {
            @Expect(String.fromUtf8Unchecked(bytes), "中文OK")
        }
    }

    @TestCase
    func appendFromUtf8UncheckedInvalidDelaysToTouch(): Unit {
        let sb = StringBuilder("base")
        unsafe { sb.appendFromUtf8Unchecked([0xE4u8, 0xB8u8]) }
        @Expect(sb.size, 6)
        @Expect(sb.toString().size, 6)
        @AssertThrows[IllegalArgumentException]({ let _ = sb.toString().toRuneArray().size })
    }

    @TestCase
    func freeNullIsSafeNoOp(): Unit {
        let np = CPointer<UInt8>()
        @Expect(np.isNull(), true)
        unsafe { LibC.free(np) }
        @Expect(true, true)
    }
}

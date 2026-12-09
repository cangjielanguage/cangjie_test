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

@Test
class TestCStrNulSizeof {
    @TestCase
    func cstringEmbeddedNulTruncates(): Unit {
        unsafe {
            let cs = unsafe { LibC.mallocCString("a\u{0}b") }
            @Expect(cs.toString(), "a")
            let chars = cs.getChars()
            @Expect(chars.read(0), 97u8)
            @Expect(chars.read(1), 0u8)
            unsafe { LibC.free(cs) }
        }
    }

    @TestCase
    func cstringNulEqualsTruncatedPlain(): Unit {
        unsafe {
            let csNul = unsafe { LibC.mallocCString("a\u{0}b") }
            let csPlain = unsafe { LibC.mallocCString("a") }
            @Expect(csNul.equals(csPlain), true)
            unsafe { LibC.free(csNul) }
            unsafe { LibC.free(csPlain) }
        }
    }

    @TestCase
    func cstringCjkBeforeNul(): Unit {
        unsafe {
            let cs = unsafe { LibC.mallocCString("中\u{0}文") }
            @Expect(cs.toString(), "中")
            unsafe { LibC.free(cs) }
        }
    }

    @TestCase
    func sizeOfCTypeMatrix(): Unit {
        @Expect(sizeOf<Int8>(), 1)
        @Expect(sizeOf<Int16>(), 2)
        @Expect(sizeOf<Int32>(), 4)
        @Expect(sizeOf<Int64>(), 8)
        @Expect(sizeOf<UInt8>(), 1)
        @Expect(sizeOf<UInt16>(), 2)
        @Expect(sizeOf<UInt32>(), 4)
        @Expect(sizeOf<UInt64>(), 8)
        @Expect(sizeOf<Float32>(), 4)
        @Expect(sizeOf<Float64>(), 8)
    }

    @TestCase
    func alignOfCTypeMatrix(): Unit {
        @Expect(alignOf<Int8>(), 1)
        @Expect(alignOf<Int16>(), 2)
        @Expect(alignOf<Int32>(), 4)
        @Expect(alignOf<Int64>(), 8)
        @Expect(alignOf<Float32>(), 4)
        @Expect(alignOf<Float64>(), 8)
    }

    @TestCase
    func mallocDrivenBySizeof(): Unit {
        unsafe {
            let p = unsafe { LibC.malloc<Int64>(count: 2) }
            p.write(0, 0x1122334455667788)
            p.write(1, 0x99)
            @Expect(p.read(0), 0x1122334455667788)
            @Expect(p.read(1), 0x99)
            unsafe { LibC.free(p) }
        }
    }
}

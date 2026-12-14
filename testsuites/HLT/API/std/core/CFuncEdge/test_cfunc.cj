/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: %n.c
// EXEC: %clang %clang_opt %n.c -o %cffi_output
// EXEC: %compiler %cmp_opt %cmp_utest_opt %ffic_opt -o %output
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.unittest.*
import std.unittest.testmacro.*
import std.core.*

foreign func cj_add(a: Int32, b: Int32): Int32
foreign func cj_neg(v: Int64): Int64
foreign func cj_mul(a: Float64, b: Float64): Float64
foreign func cj_mulf(a: Float32, b: Float32): Float32
foreign func cj_zero(): Int32
foreign func cj_sum8(a: Int64, b: Int64, c: Int64, d: Int64, e: Int64, f: Int64, g: Int64, h: Int64): Int64
foreign func cj_fact(n: UInt32): UInt64
foreign func cj_hello(): CString
foreign func cj_register(f: CFunc<(Int32) -> Int32>): Unit
foreign func cj_callcb(v: Int32): Int32
foreign func cj_ptrval(p: CPointer<Int64>): Int64
foreign func cj_ptrset(p: CPointer<Int64>, v: Int64): Unit

func outerProbe(): Int32 {
    unsafe { cj_register({ x: Int32 => x * 2 }) }
    return 0
}

@Test
class TestCFunc {
    @TestCase
    func typeMapping(): Unit {
        @Expect(unsafe { cj_add(1, 2) }, 3)
        @Expect(unsafe { cj_neg(0x7FFF_FFFF_FFFF_FFFF) }, -0x7FFF_FFFF_FFFF_FFFF)
        @Expect(unsafe { cj_mul(2.5, 4.0) }, 10.0)
        @Expect(unsafe { cj_mulf(1.5, 2.0) }, 3.0)
        @Expect(unsafe { cj_fact(20) }, 2432902008176640000u64)
    }

    @TestCase
    func zeroSum8CString(): Unit {
        @Expect(unsafe { cj_zero() }, 42)
        @Expect(unsafe { cj_sum8(1, 2, 3, 4, 5, 6, 7, 8) }, 36)
        @Expect(unsafe { cj_hello() }.toString(), "hello from C")
    }

    @TestCase
    func pointerRoundtrip(): Unit {
        let p = unsafe { LibC.malloc<Int64>(count: 1) }
        unsafe { cj_ptrset(p, 0x1122334455667788) }
        @Expect(unsafe { cj_ptrval(p) }, 0x1122334455667788)
        unsafe { LibC.free(p) }
    }

    @TestCase
    func callbackBasic(): Unit {
        unsafe { cj_register({ x: Int32 => x + 100 }) }
        @Expect(unsafe { cj_callcb(5) }, 105)
    }

    @TestCase
    func callbackLifetime(): Unit {
        let _ = outerProbe()
        @Expect(unsafe { cj_callcb(21) }, 42)
    }

    @TestCase
    func callbackInnerCatch(): Unit {
        unsafe { cj_register({ x: Int32 =>
            try {
                if (x > 0) { throw IllegalStateException("inner") }
                return x
            } catch (e: IllegalStateException) {
                return -1
            }
        }) }
        @Expect(unsafe { cj_callcb(7) }, -1)
    }
}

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

foreign func cj_readpoint(p: CPointer<UInt8>): Int64
foreign func cj_writepoint(p: CPointer<UInt8>, x: Int64, y: Int32): Unit
foreign func cj_pointsum(p: Point): Int64
foreign func cj_pointmk(x: Int64, y: Int32): Point
foreign func cj_register(f: CFunc<(Int32) -> Int32>): Unit
foreign func cj_callcb(v: Int32): Int32

@C
struct Point {
    var x: Int64
    var y: Int32
    init(x: Int64, y: Int32) {
        this.x = x
        this.y = y
    }
}

@C
func myCb(x: Int32): Int32 {
    return x + 200
}

@Test
class TestCFuncExt {
    @TestCase
    func abiLayout(): Unit {
        let buf = unsafe { LibC.malloc<UInt8>(count: 16) }
        unsafe {
            buf.write(0, 0x88u8); buf.write(1, 0x77u8); buf.write(2, 0x66u8); buf.write(3, 0x55u8)
            buf.write(4, 0x44u8); buf.write(5, 0x33u8); buf.write(6, 0x22u8); buf.write(7, 0x11u8)
            buf.write(8, 0x9Du8); buf.write(9, 0xFFu8); buf.write(10, 0xFFu8); buf.write(11, 0xFFu8)
        }
        @Expect(unsafe { cj_readpoint(buf) }, 1234605616436508453)
        unsafe { LibC.free(buf) }
    }

    @TestCase
    func typedReinterpret(): Unit {
        let buf = unsafe { LibC.malloc<UInt8>(count: 16) }
        unsafe { cj_writepoint(buf, 0x5555666677778888, 42) }
        let y32 = unsafe { CPointer<Int32>(buf).read(2) }
        @Expect(y32, 42)
        unsafe { LibC.free(buf) }
    }

    @TestCase
    func atCStructByValue(): Unit {
        let p = Point(0x11223344, -99)
        let s = unsafe { cj_pointsum(p) }
        let mk = unsafe { cj_pointmk(0x55556666, 77) }
        @Expect(s, 287453921)
        @Expect(mk.x, 0x55556666)
        @Expect(mk.y, 77)
    }

    @TestCase
    func atCFuncCallback(): Unit {
        unsafe { cj_register(myCb) }
        @Expect(unsafe { cj_callcb(5) }, 205)
    }
}

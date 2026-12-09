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

func probeI(body: () -> Unit): String {
    try {
        unsafe { body() }
        return "OK"
    } catch (e: Exception) {
        return "EX:${e.message}"
    } catch (e: Error) {
        return "ERR ${e}"
    }
}

func aMallocFree(): Unit {
    let p = unsafe { LibC.malloc<UInt8>(count: 16) }
    if (p.isNull()) { throw IllegalStateException("malloc null") }
    unsafe { LibC.free(p) }
}

func aPtrWriteRead(): Unit {
    let p = unsafe { LibC.malloc<UInt8>(count: 4) }
    unsafe { p.write(0, 0xE4u8) }
    unsafe { p.write(1, 0xB8u8) }
    unsafe { p.write(2, 0xADu8) }
    unsafe { p.write(3, 0u8) }
    let b0 = unsafe { p.read(0) }
    if (b0 != 0xE4u8) { throw IllegalStateException("read mismatch: ${b0}") }
    unsafe { LibC.free(p) }
}

func aPtrWriteNoIdx(): Unit {
    let p = unsafe { LibC.malloc<Int64>(count: 1) }
    unsafe { p.write(42) }
    let v = unsafe { p.read() }
    if (v != 42) { throw IllegalStateException("read mismatch: ${v}") }
    unsafe { LibC.free(p) }
}

func aPtrArith(): Unit {
    let p = unsafe { LibC.malloc<UInt8>(count: 4) }
    unsafe { p.write(0, 1u8) }
    unsafe { p.write(1, 2u8) }
    let q = unsafe { p + 1 }
    let v = unsafe { q.read(0) }
    if (v != 2u8) { throw IllegalStateException("arith read: ${v}") }
    unsafe { LibC.free(p) }
}

func aRawDataPair(): Unit {
    let arr: Array<Int64> = [7, 8, 9]
    let handle = unsafe { acquireArrayRawData(arr) }
    let first = unsafe { handle.pointer.read(0) }
    unsafe { releaseArrayRawData(handle) }
    if (first != 7) { throw IllegalStateException("rawdata first: ${first}") }
}

func aCStringRoundtrip(): Unit {
    let cs = unsafe { LibC.mallocCString("hello中文") }
    let s = cs.toString()
    unsafe { LibC.free(cs) }
    if (s != "hello中文") { throw IllegalStateException("cstring: ${s}") }
}

func aCStringGetChars(): Unit {
    let cs = unsafe { LibC.mallocCString("ab") }
    let chars = cs.getChars()
    let b0 = unsafe { chars.read(0) }
    let b1 = unsafe { chars.read(1) }
    let b2 = unsafe { chars.read(2) }
    unsafe { LibC.free(cs) }
    if (b0 != 97u8 || b1 != 98u8 || b2 != 0u8) { throw IllegalStateException("getChars: ${b0},${b1},${b2}") }
}

func aCStringCompare(): Unit {
    let cs = unsafe { LibC.mallocCString("abc") }
    let cs2 = unsafe { LibC.mallocCString("abc") }
    let eq = cs.equals(cs2)
    unsafe { LibC.free(cs) }
    unsafe { LibC.free(cs2) }
    if (!eq) { throw IllegalStateException("equals failed") }
}

func aCStringResource(): Unit {
    let cs = unsafe { LibC.mallocCString("res") }
    let res = cs.asResource()
    let s = res.value.toString()
    if (s != "res") { throw IllegalStateException("resource: ${s}") }
}

@Test
class TestInteropEdge {
    @TestCase
    func mallocFreePair(): Unit {
        @Expect(probeI(aMallocFree), "OK")
    }

    @TestCase
    func pointerWriteReadIndexed(): Unit {
        @Expect(probeI(aPtrWriteRead), "OK")
    }

    @TestCase
    func pointerWriteReadNoIndex(): Unit {
        @Expect(probeI(aPtrWriteNoIdx), "OK")
    }

    @TestCase
    func pointerArithmetic(): Unit {
        @Expect(probeI(aPtrArith), "OK")
    }

    @TestCase
    func rawArrayAcquireRelease(): Unit {
        @Expect(probeI(aRawDataPair), "OK")
    }

    @TestCase
    func mallocCStringToStringFree(): Unit {
        @Expect(probeI(aCStringRoundtrip), "OK")
    }

    @TestCase
    func cStringGetChars(): Unit {
        @Expect(probeI(aCStringGetChars), "OK")
    }

    @TestCase
    func cStringEquals(): Unit {
        @Expect(probeI(aCStringCompare), "OK")
    }

    @TestCase
    func cStringResource(): Unit {
        @Expect(probeI(aCStringResource), "OK")
    }
}

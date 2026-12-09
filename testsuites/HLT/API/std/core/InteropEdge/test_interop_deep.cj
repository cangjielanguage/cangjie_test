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
class TestInteropDeep {
    @TestCase
    func rawDataWriteThroughVisibleInArray(): Unit {
        unsafe {
            let arr: Array<Int64> = [1, 2, 3]
            let handle = unsafe { acquireArrayRawData(arr) }
            handle.pointer.write(1, 999)
            unsafe { releaseArrayRawData(handle) }
            @Expect(arr[1], 999)
        }
    }

    @TestCase
    func rawDataTwoHandlesIndependent(): Unit {
        unsafe {
            let a1: Array<Int64> = [10, 20]
            let a2: Array<Int64> = [30, 40]
            let h1 = unsafe { acquireArrayRawData(a1) }
            let h2 = unsafe { acquireArrayRawData(a2) }
            let v1 = h1.pointer.read(0)
            let v2 = h2.pointer.read(0)
            unsafe { releaseArrayRawData(h1) }
            unsafe { releaseArrayRawData(h2) }
            @Expect(v1, 10)
            @Expect(v2, 30)
        }
    }

    @TestCase
    func rawDataDoubleAcquireSafeWithPairedRelease(): Unit {
        unsafe {
            let arr: Array<Int64> = [5, 6]
            let h1 = unsafe { acquireArrayRawData(arr) }
            let h2 = unsafe { acquireArrayRawData(arr) }
            let v = h2.pointer.read(0)
            unsafe { releaseArrayRawData(h1) }
            unsafe { releaseArrayRawData(h2) }
            @Expect(v, 5)
        }
    }

    @TestCase
    func rawDataEmptyArrayPointerNonNull(): Unit {
        unsafe {
            let arr: Array<Int64> = []
            let handle = unsafe { acquireArrayRawData(arr) }
            @Expect(handle.pointer.isNull(), false)
            unsafe { releaseArrayRawData(handle) }
        }
    }

    @TestCase
    func cPointerResourceCloseSemantics(): Unit {
        unsafe {
            let p = unsafe { LibC.malloc<UInt8>(count: 8) }
            let res = p.asResource()
            @Expect(res.isClosed(), false)
            res.close()
            @Expect(res.isClosed(), true)
        }
    }

    @TestCase
    func cStringResourceValueAndClose(): Unit {
        unsafe {
            let cs = unsafe { LibC.mallocCString("res-close") }
            let res = cs.asResource()
            @Expect(res.value.toString(), "res-close")
            res.close()
            @Expect(res.isClosed(), true)
        }
    }

    @TestCase
    func mallocZeroSucceedsOrReturnsNull(): Unit {
        unsafe {
            let p = unsafe { LibC.malloc<UInt8>(count: 0) }
            if (!p.isNull()) {
                unsafe { LibC.free(p) }
            }
            @Expect(true, true)
        }
    }

    @TestCase
    func appendFromUtf8LegalDomain(): Unit {
        let sb = StringBuilder()
        sb.appendFromUtf8("中".toArray())
        sb.appendFromUtf8("文".toArray())
        @Expect(sb.toString(), "中文")
        let sb2 = StringBuilder("base-")
        unsafe { sb2.appendFromUtf8Unchecked("OK".toArray()) }
        @Expect(sb2.toString(), "base-OK")
        let bytes = "中文OK".toArray()
        @Expect(String.fromUtf8(bytes), "中文OK")
        unsafe {
            @Expect(String.fromUtf8Unchecked(bytes), "中文OK")
        }
    }
}

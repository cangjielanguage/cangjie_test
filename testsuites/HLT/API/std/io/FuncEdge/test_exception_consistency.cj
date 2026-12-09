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

import std.io.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func typeOfX(e: Exception): String {
    let s = e.toString()
    var i = 0
    while (i < s.size && s[i] != 58) {
        i += 1
    }
    if (i < s.size) {
        return String.fromUtf8(s.toArray().slice(0, i))
    }
    s
}

func clsX(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return typeOfX(e)
    }
}

func strOfXm(b: Array<Byte>): String {
    String.fromUtf8(b)
}

@Test
class TestExceptionConsistencyMatrix {
    @TestCase
    func sameShapeSameFamilyAcrossApis(): Unit {
        var inconsistent = 0
        let s1 = ByteBuffer("abcdef".toArray())
        s1.read(Array<Byte>(2, repeat: 0))
        let e1 = clsX { let _ = s1.read(Array<Byte>()) }
        let bis1 = BufferedInputStream(ByteBuffer("abcdef".toArray()))
        bis1.read(Array<Byte>(2, repeat: 0))
        let e2 = clsX { let _ = bis1.read(Array<Byte>()) }
        if (e1 != e2) {
            inconsistent += 1
            println("OBS xm-emptybuf-inconsistent ${e1} vs ${e2}")
        }
        let e3 = clsX { ByteBuffer("abc".toArray()).seek(SeekPosition.Begin(-1)) }
        let e4 = clsX { BufferedInputStream(ByteBuffer("abc".toArray())).seek(SeekPosition.Begin(-1)) }
        if (e3 != e4) {
            inconsistent += 1
            println("OBS xm-seekneg-inconsistent ${e3} vs ${e4}")
        }
        let s3 = ByteBuffer("abc".toArray())
        s3.seek(SeekPosition.Current(11))
        let e5 = clsX { let _ = s3.read(Array<Byte>(2, repeat: 0)) }
        let bis3 = BufferedInputStream(ByteBuffer("abc".toArray()))
        bis3.seek(SeekPosition.Current(11))
        let e6 = clsX { let _ = bis3.read(Array<Byte>(2, repeat: 0)) }
        if (e5 != e6) {
            inconsistent += 1
            println("OBS xm-pastend-inconsistent ${e5} vs ${e6}")
        }
        let bad: Array<Byte> = [0xC3u8, 0x28u8]
        let e7 = clsX { let _ = readString(ByteBuffer(bad)) }
        let e8 = clsX { let _ = StringReader(ByteBuffer(bad)).readToEnd() }
        let e9 = clsX { let _ = StringReader(ByteBuffer(bad)).readln() }
        let e10 = clsX { let _ = StringReader(ByteBuffer(bad)).read() }
        if (e7 != e8 || e7 != e9 || e7 != e10) {
            inconsistent += 1
            println("OBS xm-invalidutf8-inconsistent ${e7}/${e8}/${e9}/${e10}")
        }
        let e11 = clsX { ByteBuffer("abc".toArray()).setLength(-1) }
        let e12 = clsX { ByteBuffer("abc".toArray()).reserve(-1) }
        let e13 = clsX { let _ = ByteBuffer(-1) }
        let e14 = clsX { let _ = BufferedInputStream(ByteBuffer(), -1) }
        if (e11 != e12 || e13 != e14) {
            inconsistent += 1
            println("OBS xm-neg-inconsistent ${e11}/${e12}/${e13}/${e14}")
        }
        let trunc: Array<Byte> = [0xE4u8, 0xBDu8]
        let e15 = clsX { let _ = readString(ByteBuffer(trunc)) }
        let e16 = clsX { let _ = readString(BufferedInputStream(ByteBuffer(trunc), 4)) }
        if (e15 != e16) {
            inconsistent += 1
            println("OBS xm-trunc-inconsistent ${e15} vs ${e16}")
        }
        let e17 = clsX { let _ = ChainedInputStream<ByteBuffer>(Array<ByteBuffer>()) }
        let e18 = clsX { let _ = MultiOutputStream<ByteBuffer>(Array<ByteBuffer>()) }
        if (e17 != e18) {
            inconsistent += 1
            println("OBS xm-empty-inconsistent ${e17} vs ${e18}")
        }
        @Expect(inconsistent, 0)
    }
}

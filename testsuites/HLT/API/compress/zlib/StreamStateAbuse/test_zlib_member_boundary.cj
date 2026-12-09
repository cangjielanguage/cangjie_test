/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.io.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

func bufOf(bytes: Array<UInt8>): ByteBuffer {
    let b = ByteBuffer()
    b.write(bytes)
    return b
}

func gzipOf(data: Array<UInt8>): Array<UInt8> {
    let cbuf = ByteBuffer()
    let cis = CompressInputStream(bufOf(data), wrap: GzipFormat)
    let one = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = cis.read(one)
        if (n == 0) { break }
        cbuf.write(one[0..n])
    }
    cis.close()
    return readToEnd(cbuf)
}

func cat(a: Array<UInt8>, b: Array<UInt8>): Array<UInt8> {
    let out = Array<UInt8>(a.size + b.size, repeat: 0)
    var i: Int64 = 0
    while (i < a.size) { out[i] = a[i]; i += 1 }
    i = 0
    while (i < b.size) { out[a.size + i] = b[i]; i += 1 }
    return out
}

func decodeStream(arr: Array<UInt8>, bufLen!: Int64 = 4096): (String, Array<UInt8>) {
    var out = Array<UInt8>(0, repeat: 0)
    var kind = "OK"
    try {
        let d = DecompressInputStream(bufOf(arr), wrap: GzipFormat, bufLen: bufLen)
        let b = Array<UInt8>(1024, repeat: 0)
        while (true) {
            let n = d.read(b)
            if (n == 0) { break }
            let nb = Array<UInt8>(out.size + n, repeat: 0)
            var i: Int64 = 0
            while (i < out.size) { nb[i] = out[i]; i += 1 }
            i = 0
            while (i < n) { nb[out.size + i] = b[i]; i += 1 }
            out = nb
        }
        d.close()
    } catch (e: ZlibException) {
        kind = "ZLIBEX"
    } catch (e: Exception) {
        kind = "OTHER"
    }
    return (kind, out)
}

@Test
class TestZlibMemberBoundary {
    @TestCase
    func singleMemberSanity(): Unit {
        let (k, got) = decodeStream(gzipOf("AAAA".toArray()))
        @Assert(k, "OK")
        @Assert(got, "AAAA".toArray())
    }

    @TestCase
    func twoMembersDecodeFullyViaInputStream(): Unit {
        let two = cat(gzipOf("AAAA".toArray()), gzipOf("BBBB".toArray()))
        let (k, got) = decodeStream(two)
        @Assert(k, "OK")
        @Assert(got, "AAAABBBB".toArray())
    }

    @TestCase
    func twoMembersDecodeFullyViaOutputStream(): Unit {
        let two = cat(gzipOf("AAAA".toArray()), gzipOf("BBBB".toArray()))
        let sink = ByteBuffer()
        let dos = DecompressOutputStream(sink, wrap: GzipFormat)
        dos.write(two)
        dos.close()
        @Assert(readToEnd(sink), "AAAABBBB".toArray())
    }

    @TestCase
    func threeMembersDecodeFully(): Unit {
        let three = cat(cat(gzipOf("A".toArray()), gzipOf("B".toArray())), gzipOf("C".toArray()))
        let (k, got) = decodeStream(three)
        @Assert(k, "OK")
        @Assert(got, "ABC".toArray())
    }

    @TestCase
    func smallBufLenStillDecodesAllMembers(): Unit {
        let two = cat(gzipOf("AAAA".toArray()), gzipOf("BBBB".toArray()))
        let (k, got) = decodeStream(two, bufLen: 1)
        @Assert(k, "OK")
        @Assert(got, "AAAABBBB".toArray())
    }

    @TestCase
    func truncatedTrailingMemberNeverUnexpectedException(): Unit {
        let m1 = gzipOf("state-probe-payload-1234567890".toArray())
        let m2 = gzipOf("SECOND-MEMBER-DATA".toArray())
        var cut: Int64 = 1
        while (cut < m2.size) {
            let (k, got) = decodeStream(cat(m1, m2[0..cut]))
            @Assert(k != "OTHER", true)
            @Assert(got.size > 0, true)
            cut += 1
        }
    }
}

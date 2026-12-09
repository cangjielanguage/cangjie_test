/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

import std.io.*
import std.collection.*


var failures = 0

func check(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failures += 1
    }
}

func bytesEq(a: Array<Byte>, b: Array<Byte>): Bool {
    if (a.size != b.size) {
        return false
    }
    for (i in 0..a.size) {
        if (a[i] != b[i]) {
            return false
        }
    }
    true
}

func showBytes(b: Array<Byte>): String {
    var sb = "["
    for (i in 0..b.size) {
        sb += "${b[i]}"
        if (i + 1 < b.size) {
            sb += ","
        }
    }
    sb += "]"
    sb
}

class OverSrc <: InputStream {
    let data: Array<Byte>
    let delta: Int64
    var pos: Int64 = 0
    init(d: Array<Byte>, delta: Int64) {
        data = d
        this.delta = delta
    }
    public func read(buffer: Array<Byte>): Int64 {
        var n = data.size - pos
        if (n > 4) { n = 4 }
        if (n > buffer.size) { n = buffer.size }
        if (n < 0) { n = 0 }
        for (i in 0..n) { buffer[i] = data[pos + i] }
        pos += n
        if (n == 0) { return 0 }
        return n + delta
    }
}

class UnderSrc <: InputStream {
    let data: Array<Byte>
    var pos: Int64 = 0
    init(d: Array<Byte>) { data = d }
    public func read(buffer: Array<Byte>): Int64 {
        var n = data.size - pos
        if (n > 4) { n = 4 }
        if (n > buffer.size) { n = buffer.size }
        if (n < 0) { n = 0 }
        for (i in 0..n) { buffer[i] = data[pos + i] }
        pos += n
        if (n == 0) { return 0 }
        return n - 2
    }
}

main(): Int64 {
    let C8 = "ABCDEFGH".toArray()
    let C12 = "ABCDEFGHIJKL".toArray()

    var d1 = "THROW"
    var n1: Int64 = -1
    var got1 = ArrayList<Byte>()
    try {
        let dst = ByteBuffer()
        n1 = copy(OverSrc(C8, 3), to: dst)
        d1 = "OK"
        for (b in dst.bytes()) { got1.add(b) }
    } catch (e: Exception) {
        d1 = "THROW|${e.message}"
    }
    check("redCopyOverclaimShouldDeliverExactBytes", d1 == "OK" && n1 == 8 && bytesEq(got1.toArray(), C8),
        "${d1} n=${n1} dst=${showBytes(got1.toArray())}")

    var d2 = "THROW"
    var n2: Int64 = -1
    var got2 = ArrayList<Byte>()
    try {
        let dst2 = ByteBuffer()
        n2 = copy(OverSrc(C8, 1000000), to: dst2)
        d2 = "OK"
        for (b in dst2.bytes()) { got2.add(b) }
    } catch (e: Exception) {
        d2 = "THROW|${e.message}"
    }
    check("redCopyExtremeOverclaimShouldNotCrash", d2 == "OK" && n2 == 8 && bytesEq(got2.toArray(), C8),
        "${d2} n=${n2} dst=${showBytes(got2.toArray())}")

    var d3 = "THROW"
    var n3: Int64 = -1
    var got3 = ArrayList<Byte>()
    try {
        let dst3 = ByteBuffer()
        n3 = copy(UnderSrc(C12), to: dst3)
        d3 = "OK"
        for (b in dst3.bytes()) { got3.add(b) }
    } catch (e: Exception) {
        d3 = "THROW|${e.message}"
    }
    check("greenCopyUnderclaimShouldDeliverCountBytes", d3 == "OK" && n3 == 6 && bytesEq(got3.toArray(), "ABEFIJ".toArray()),
        "${d3} n=${n3} dst=${showBytes(got3.toArray())}")

    return failures
}

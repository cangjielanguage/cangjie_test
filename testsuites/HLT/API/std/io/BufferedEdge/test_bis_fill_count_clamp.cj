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

func drain(s: InputStream): Array<Byte> {
    var acc = ArrayList<Byte>()
    var guard = 0
    while (guard < 64) {
        guard += 1
        let buf = Array<Byte>(4, repeat: 0)
        let k = s.read(buf)
        if (k == 0) { break }
        if (k < 0) { continue }
        let take = k
        for (i in 0..take) { acc.add(buf[i]) }
    }
    acc.toArray()
}

main(): Int64 {
    let C8 = "ABCDEFGH".toArray()
    let C12 = "ABCDEFGHIJKL".toArray()

    let s1 = OverSrc(C8, 5)
    let bis1 = BufferedInputStream(s1, 4)
    var r1 = "OK"
    var got1 = ArrayList<Byte>()
    try {
        let g = drain(bis1)
        for (b in g) { got1.add(b) }
    } catch (e: Exception) {
        r1 = "THROW|${e.message}"
    }
    check("redBisFillOverclaimShouldDeliverCorpus", r1 == "OK" && bytesEq(got1.toArray(), C8),
        "${r1} got=${showBytes(got1.toArray())}")

    let s2 = OverSrc(C8, 5)
    let bis2 = BufferedInputStream(s2, 4)
    var r2 = "OK"
    var got2 = ArrayList<Byte>()
    try {
        var guard = 0
        while (guard < 64) {
            guard += 1
            let b = bis2.readByte()
            if (b == None) { break }
            got2.add(b.getOrThrow())
        }
    } catch (e: Exception) {
        r2 = "THROW|${e.message}"
    }
    check("redBisFillOverclaimReadByteShouldDeliverCorpus", r2 == "OK" && bytesEq(got2.toArray(), C8),
        "${r2} got=${showBytes(got2.toArray())}")

    let s3 = OverSrc(C8, 5)
    let bis3 = BufferedInputStream(BufferedInputStream(s3, 4), 4)
    var r3 = "OK"
    var got3 = ArrayList<Byte>()
    try {
        let g = drain(bis3)
        for (b in g) { got3.add(b) }
    } catch (e: Exception) {
        r3 = "THROW|${e.message}"
    }
    check("redBisNestedFillOverclaimShouldDeliverCorpus", r3 == "OK" && bytesEq(got3.toArray(), C8),
        "${r3} got=${showBytes(got3.toArray())}")

    let s4 = UnderSrc(C12)
    let bis4 = BufferedInputStream(s4, 4)
    var got4 = ArrayList<Byte>()
    try {
        let g = drain(bis4)
        for (b in g) { got4.add(b) }
    } catch (e: Exception) {
        got4.add(0)
    }
    check("greenBisUnderclaimShouldDeliverCountBytes", bytesEq(got4.toArray(), "ABEFIJ".toArray()),
        "got=${showBytes(got4.toArray())}")

    let s5 = OverSrc(C8, 5)
    var d5 = "OK"
    var got5 = ArrayList<Byte>()
    try {
        let ch = ChainedInputStream([s5, ByteBuffer("TAIL".toArray())])
        var guard = 0
        while (guard < 64) {
            guard += 1
            let buf = Array<Byte>(4, repeat: 0)
            let k = ch.read(buf)
            if (k == 0) { break }
            let take = if (k > 4) { 4 } else { k }
            for (i in 0..take) { got5.add(buf[i]) }
        }
    } catch (e: Exception) {
        d5 = "THROW|${e.message}"
        got5.add(0)
    }
    var exp5 = ArrayList<Byte>()
    for (b in C8) { exp5.add(b) }
    for (b in "TAIL".toArray()) { exp5.add(b) }
    check("greenChainedOverclaimDeliveryShouldClamp", d5 == "OK" && bytesEq(got5.toArray(), exp5.toArray()),
        "${d5} got=${showBytes(got5.toArray())}")

    let s6 = OverSrc(C8, 5)
    var d6 = "OK"
    var maxReturned: Int64 = 0
    try {
        let ch6 = ChainedInputStream([s6])
        var guard = 0
        while (guard < 16) {
            guard += 1
            let buf = Array<Byte>(4, repeat: 0)
            let k = ch6.read(buf)
            if (k == 0) { break }
            if (k > maxReturned) { maxReturned = k }
        }
    } catch (e: Exception) {
        d6 = "THROW|${e.message}"
    }
    check("redChainedReturnedCountShouldBeClamped", d6 == "OK" && maxReturned <= 4,
        "${d6} maxReturned=${maxReturned} (passthrough shape = 9 while delivering 4)")

    return failures
}

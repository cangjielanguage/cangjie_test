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

class NegSrc <: InputStream {
    let data: Array<Byte>
    var pos: Int64 = 0
    var injected: Bool = false
    init(d: Array<Byte>) { data = d }
    public func read(buffer: Array<Byte>): Int64 {
        if (pos >= data.size) { return 0 }
        if (!injected && pos == 3) {
            injected = true
            return -1
        }
        var n = data.size - pos
        if (n > 1) { n = 1 }
        if (n > buffer.size) { n = buffer.size }
        for (i in 0..n) { buffer[i] = data[pos + i] }
        pos += n
        return n
    }
}

main(): Int64 {
    let C8 = "ABCDEFGH".toArray()

    var d1 = "THROW"
    var got1 = ArrayList<Byte>()
    try {
        let bis = BufferedInputStream(NegSrc(C8), 4)
        var guard = 0
        while (guard < 64) {
            guard += 1
            let buf = Array<Byte>(4, repeat: 0)
            let k = bis.read(buf)
            if (k == 0) { break }
            if (k < 0) { continue }
            for (i in 0..k) { got1.add(buf[i]) }
        }
        d1 = "OK"
    } catch (e: Exception) {
        d1 = "THROW|${e.message}"
    }
    check("redBisNegativeShouldNotSilentEof", d1 == "OK" && got1.size == 8,
        "${d1} got=${showBytes(got1.toArray())} (silent-EOF shape = [65,66,67])")

    var d2 = "THROW"
    var n2: Int64 = -1
    var got2 = ArrayList<Byte>()
    try {
        let dst = ByteBuffer()
        n2 = copy(NegSrc(C8), to: dst)
        d2 = "OK"
        for (b in dst.bytes()) { got2.add(b) }
    } catch (e: Exception) {
        d2 = "THROW|${e.message}"
    }
    check("redCopyNegativeShouldNotSilentEof", d2 == "OK" && n2 == 8 && got2.size == 8,
        "${d2} n=${n2} (silent-EOF shape = n=3)")

    var d3 = "NO-THROW"
    var got3 = ArrayList<Byte>()
    try {
        let ch = ChainedInputStream([NegSrc(C8), ByteBuffer("TAIL".toArray())])
        var guard = 0
        while (guard < 64) {
            guard += 1
            let buf = Array<Byte>(4, repeat: 0)
            let k = ch.read(buf)
            if (k == 0) { break }
            if (k < 0) { continue }
            for (i in 0..k) { got3.add(buf[i]) }
        }
    } catch (e: Exception) {
        d3 = "THROW|${e.message}"
    }
    check("redChainedNegativeShouldNotThrow", d3 == "NO-THROW" && got3.size == 12,
        "${d3} got=${showBytes(got3.toArray())} (exception shape: Failed to read data ... index '0')")

    var d4 = "THROW"
    var got4 = ""
    try {
        let sr = StringReader(BufferedInputStream(NegSrc(C8), 4))
        let l = sr.readln()
        if (let Some(v) <- l) {
            got4 = v
            d4 = "OK"
        } else {
            got4 = "<None>"
            d4 = "OK"
        }
    } catch (e: Exception) {
        d4 = "THROW|${e.message}"
    }
    check("redReadlnNegativeShouldNotSilentEof", d4 == "OK" && got4 == "ABCDEFGH",
        "${d4} line=\"${got4}\" (silent-EOF shape = \"ABC\")")

    return failures
}

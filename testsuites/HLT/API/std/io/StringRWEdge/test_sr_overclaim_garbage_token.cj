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

class OverSrcSr <: InputStream {
    let data: Array<Byte>
    let delta: Int64
    var pos: Int64 = 0
    init(d: Array<Byte>, delta: Int64) {
        data = d
        this.delta = delta
    }
    public func read(buffer: Array<Byte>): Int64 {
        var n = data.size - pos
        if (n > 4) {
            n = 4
        }
        if (n > buffer.size) {
            n = buffer.size
        }
        if (n < 0) {
            n = 0
        }
        for (i in 0..n) {
            buffer[i] = data[pos + i]
        }
        pos += n
        if (n == 0) {
            return 0
        }
        return n + delta
    }
}

main(): Int64 {
    let s1 = OverSrcSr("ABCD".toArray(), 2)
    let sr1 = StringReader(BufferedInputStream(s1, 4096))
    var d1 = "THROW"
    var tok1 = ""
    var len1: Int64 = -1
    try {
        let l = sr1.readln()
        if (let Some(v) <- l) {
            tok1 = v
            len1 = v.toArray().size
            d1 = "OK"
        } else {
            d1 = "None"
        }
    } catch (e: Exception) {
        d1 = "THROW|${e.message}"
    }
    check("redSrReadlnOverclaimNulGarbage", d1 == "OK" && len1 == 4 && tok1 == "ABCD",
        "${d1} len=${len1} (garbage shape = len 6 with NUL tail)")

    let s2 = OverSrcSr("ABCD".toArray(), 2)
    let sr2 = StringReader(BufferedInputStream(s2, 4096))
    var d2 = "THROW"
    var tok2 = ""
    var len2: Int64 = -1
    try {
        let u = sr2.readUntil(Rune(46))
        if (let Some(v) <- u) {
            tok2 = v
            len2 = v.toArray().size
            d2 = "OK"
        } else {
            d2 = "None"
        }
    } catch (e: Exception) {
        d2 = "THROW|${e.message}"
    }
    check("redSrReadUntilOverclaimNulGarbage", d2 == "OK" && len2 == 4 && tok2 == "ABCD",
        "${d2} len=${len2} (garbage shape = len 6 with NUL tail)")

    let ctl = StringReader(ByteBuffer("ABCD".toArray()))
    var d3 = "THROW"
    var tok3 = ""
    try {
        let l = ctl.readln()
        if (let Some(v) <- l) {
            tok3 = v
            d3 = "OK"
        } else {
            tok3 = "<None>"
        }
    } catch (e: Exception) {
        d3 = "THROW|${e.message}"
    }
    check("greenSrHonestControl", d3 == "OK" && tok3 == "ABCD", "${d3} got=${tok3}")

    return failures
}

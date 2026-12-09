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

class LieRemainSrc <: InputStream & Seekable {
    let data: Array<Byte>
    let claimExtra: Int64
    var pos: Int64 = 0
    init(d: Array<Byte>, claimExtra: Int64) {
        data = d
        this.claimExtra = claimExtra
    }
    public func read(buffer: Array<Byte>): Int64 {
        var n = data.size - pos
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
        return n
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case Begin(d) => pos = d
            case Current(d) => pos += d
            case End(d) => pos = data.size + d
        }
        pos
    }
    public prop position: Int64 {
        get() { pos }
    }
    public prop remainLength: Int64 {
        get() {
            (data.size - pos) + claimExtra
        }
    }
}

main(): Int64 {
    let s1 = LieRemainSrc("ABCDEFGH".toArray(), 8_000_000)
    var d1 = "THROW"
    var len1: Int64 = -1
    try {
        let str = readString(s1)
        d1 = "OK"
        len1 = str.toArray().size
    } catch (e: Exception) {
        d1 = "THROW|${e.message}"
    }
    check("redReadStringClaimAmplification", d1 == "OK" && len1 == 8,
        "${d1} len=${len1} (amplification shape = 8000008, head ABCDEFGH + NULs)")

    let s2 = LieRemainSrc("ABCDEFGH".toArray(), 4_000_000)
    var d2 = "THROW"
    var len2: Int64 = -1
    try {
        let str = unsafe { readStringUnchecked(s2) }
        d2 = "OK"
        len2 = str.toArray().size
    } catch (e: Exception) {
        d2 = "THROW|${e.message}"
    }
    check("redReadStringUncheckedClaimAmplification", d2 == "OK" && len2 == 8,
        "${d2} len=${len2} (amplification shape = 4000008)")

    let s3 = LieRemainSrc("ABCDEFGH".toArray(), 0)
    var d3 = "THROW"
    var got3 = ""
    try {
        let str = readString(s3)
        d3 = "OK"
        got3 = str
    } catch (e: Exception) {
        d3 = "THROW|${e.message}"
    }
    check("greenReadStringHonestRemainExact", d3 == "OK" && got3 == "ABCDEFGH",
        "${d3} got=${got3}")

    return failures
}

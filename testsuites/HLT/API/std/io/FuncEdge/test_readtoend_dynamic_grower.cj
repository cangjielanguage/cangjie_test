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

class GrowingSrc <: InputStream & Seekable {
    var data: ArrayList<Byte>
    let maxLen: Int64
    var pos: Int64 = 0
    init(initLen: Int64, maxLen: Int64) {
        data = ArrayList<Byte>()
        for (i in 0..initLen) {
            data.add(UInt8(65 + i % 26))
        }
        this.maxLen = maxLen
    }
    public func read(buffer: Array<Byte>): Int64 {
        var n = data.size - pos
        if (n > 3) {
            n = 3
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
        if (data.size < maxLen) {
            let tail = data.size
            for (i in 0..3) {
                data.add(UInt8(65 + (tail + i) % 26))
            }
        }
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
            let r = data.size - pos
            if (r < 0) { 0 } else { r }
        }
    }
}

main(): Int64 {
    let g1 = GrowingSrc(6, 24)
    var d1 = "THROW"
    var n1: Int64 = -1
    try {
        let arr = readToEnd(g1)
        d1 = "OK"
        n1 = arr.size
    } catch (e: Exception) {
        d1 = "THROW|${e.message}"
    }
    check("redReadToEndHonestGrowerTruncation", d1 == "OK" && n1 == 24,
        "${d1} got=${n1}B (truncation shape = 6)")

    let g2 = GrowingSrc(6, 24)
    var d2 = "THROW"
    var n2: Int64 = -1
    try {
        let dst = ByteBuffer()
        n2 = copy(g2, to: dst)
        d2 = "OK"
    } catch (e: Exception) {
        d2 = "THROW|${e.message}"
    }
    check("greenCopyHonestGrowerFull", d2 == "OK" && n2 == 24, "${d2} n=${n2}")

    return failures
}

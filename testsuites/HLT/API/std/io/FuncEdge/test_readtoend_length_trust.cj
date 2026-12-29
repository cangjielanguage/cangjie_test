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

import std.fs.*
import std.env.*

class LengthLiesSrc32 <: InputStream & Seekable {
    let data: Array<Byte>
    var pos: Int64 = 0
    let lieLength: Int64
    init(data: Array<Byte>, lieLength: Int64) {
        this.data = data
        this.lieLength = lieLength
    }
    public func read(buffer: Array<Byte>): Int64 {
        var take = data.size - pos
        if (take > buffer.size) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        return take
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case Begin(d) =>
                pos = d
                d
            case Current(d) =>
                pos += d
                pos
            case End(d) =>
                pos = data.size + d
                pos
        }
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
    public prop length: Int64 {
        get() { lieLength }
    }
}

var failures = 0

func check(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failures += 1
    }
}

func sizedReadToEnd(data: Array<Byte>, lie: Int64): Int64 {
    let s = LengthLiesSrc32(data, lie)
    readToEnd(s).size
}

main(): Int64 {
    var data100 = ArrayList<Byte>()
    for (i in 0..100) {
        data100.add(UInt8(65 + i % 26))
    }
    let d100 = data100.toArray()

    let got1 = sizedReadToEnd(d100, 10)
    check("rp1-length-lies-small-truncates", got1 == 100,
        "got=${got1}B (oracle 100B; issue 32: one-shot path trusts length)")

    let got2 = sizedReadToEnd("0123456789".toArray(), 100)
    check("gp2-length-large-adaptive", got2 == 10, "got=${got2}B")


    let got3 = sizedReadToEnd(d100, 0)
    check("gp3-length-zero-block-loop", got3 == 100, "got=${got3}B")

    let p = "${getTempDirectory().join("cjhunt_rtl_file.txt")}"
    let fw = File(p, OpenMode.Write)
    fw.write("0123456789".toArray())
    fw.close()
    let fr = File(p, OpenMode.Read)
    let got4 = readToEnd(fr).size
    fr.close()
    let _ = removeIfExists(p)
    check("gp4-length-truthful-file", got4 == 10, "got=${got4}B")

    println("failures=${failures}")
    return failures
}

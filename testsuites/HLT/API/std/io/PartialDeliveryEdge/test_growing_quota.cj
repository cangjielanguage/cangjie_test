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

func obs(name: String, detail: String): Unit {
    println("OBS ${name} ${detail}")
}

func strOfG(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func bytesEqG(a: Array<Byte>, b: Array<Byte>): Bool {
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

class GrowingSource <: InputStream {
    let data: Array<Byte>
    public var pos: Int64 = 0
    public var quota: Int64 = 1
    init(data: Array<Byte>) {
        this.data = data
    }
    public func read(buffer: Array<Byte>): Int64 {
        if (pos >= data.size) {
            return 0
        }
        var take = quota
        quota += 1
        if (data.size - pos < take) {
            take = data.size - pos
        }
        if (buffer.size < take) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        take
    }
}

class ShrinkingSource <: InputStream {
    let data: Array<Byte>
    public var pos: Int64 = 0
    public var quota: Int64
    init(data: Array<Byte>) {
        this.data = data
        this.quota = data.size
    }
    public func read(buffer: Array<Byte>): Int64 {
        if (pos >= data.size) {
            return 0
        }
        if (quota < 1) {
            quota = 1
        }
        var take = quota
        quota -= 1
        if (data.size - pos < take) {
            take = data.size - pos
        }
        if (buffer.size < take) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        take
    }
}

main(): Int64 {
    let payload = "GrowingQuotaReassembly-你好😀-0123456789-abcdefghijklmnopqrstuvwxyz".toArray()

    for (cap in [1, 3, 16, 4096]) {
        let bis = BufferedInputStream(GrowingSource(payload), cap)
        var acc = ArrayList<Byte>()
        while (true) {
            let b = Array<Byte>(64, repeat: 0)
            let k = bis.read(b)
            if (k == 0) {
                break
            }
            for (i in 0..k) {
                acc.add(b[i])
            }
        }
        check("gr-bis-cap${cap}", strOfG(acc.toArray()) == strOfG(payload), "len=${acc.toArray().size}")
    }
    let dst = ByteBuffer()
    let n = copy(GrowingSource(payload), to: dst)
    check("gr-copy", n == payload.size && bytesEqG(readToEnd(dst), payload), "n=${n}")
    let ch = ChainedInputStream([GrowingSource(payload), GrowingSource("tail".toArray())])
    var acc2 = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(64, repeat: 0)
        let k = ch.read(b)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc2.add(b[i])
        }
    }
    check("gr-chained", strOfG(acc2.toArray()) == strOfG(payload) + "tail", "len=${acc2.toArray().size}")
    let ascii = "GrowingQuotaASCII-0123456789-abcdefghijklmnopqrstuvwxyz".toArray()
    let sr = StringReader(GrowingSource(ascii))
    var runes = ""
    while (true) {
        let c = sr.read()
        if (c == None) {
            break
        }
        runes += c.getOrThrow().toString()
    }
    check("gr-stringreader", runes == strOfG(ascii), "len=${runes.size}")

    let bis2 = BufferedInputStream(ShrinkingSource(payload), 4096)
    var acc3 = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(64, repeat: 0)
        let k = bis2.read(b)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc3.add(b[i])
        }
    }
    check("shr-bis", strOfG(acc3.toArray()) == strOfG(payload), "len=${acc3.toArray().size}")

    obs("gr-quota-note", "growing quota never clamps to 0 mid-stream; transitions exercised at every boundary")

    return failures
}

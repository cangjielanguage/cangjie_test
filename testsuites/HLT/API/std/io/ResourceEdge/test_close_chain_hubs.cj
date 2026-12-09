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

func min2(a: Int64, b: Int64): Int64 {
    if (a < b) { a } else { b }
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

class CountOut <: OutputStream & Resource {
    public var closes: Int64 = 0
    public var flushes: Int64 = 0
    let data: ArrayList<Byte> = ArrayList<Byte>()
    public func write(buffer: Array<Byte>): Unit {
        for (i in 0..buffer.size) {
            data.add(buffer[i])
        }
    }
    public func flush(): Unit {
        flushes += 1
    }
    public func isClosed(): Bool {
        closes > 0
    }
    public func close(): Unit {
        closes += 1
    }
}

class CountIn <: InputStream & Resource {
    let data: Array<Byte>
    var pos: Int64 = 0
    var closes: Int64 = 0
    init(d: Array<Byte>) {
        data = d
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
    public func isClosed(): Bool {
        closes > 0
    }
    public func close(): Unit {
        closes += 1
    }
}

func contentOf(c: CountOut): String {
    showBytes(c.data.toArray())
}

func drain(s: InputStream, chunk: Int64): Array<Byte> {
    var acc = ArrayList<Byte>()
    var guard = 0
    while (guard < 64) {
        guard += 1
        let buf = Array<Byte>(chunk, repeat: 0)
        let k = s.read(buf)
        if (k == 0) {
            break
        }
        if (k < 0) {
            continue
        }
        let take = min2(k, chunk)
        for (i in 0..take) {
            acc.add(buf[i])
        }
    }
    acc.toArray()
}

main(): Int64 {
    let o1 = CountOut()
    let bos1 = BufferedOutputStream(o1, 4)
    bos1.write("AB".toArray())
    bos1.close()
    check("cl-bos-close-cascade", o1.isClosed() && contentOf(o1) == "[65,66]",
        "closed=${o1.isClosed()} content=${contentOf(o1)}")

    let o2 = CountOut()
    let bos2 = BufferedOutputStream(BufferedOutputStream(o2, 4), 4)
    bos2.write("N".toArray())
    bos2.close()
    check("cl-bos-nested-close-cascade", o2.isClosed() && contentOf(o2) == "[78]",
        "closed=${o2.isClosed()} content=${contentOf(o2)}")

    let o3 = CountOut()
    try (bos3 = BufferedOutputStream(o3, 4)) {
        bos3.write("T".toArray())
    }
    check("cl-twr-close-cascade", o3.isClosed() && contentOf(o3) == "[84]",
        "closed=${o3.isClosed()} content=${contentOf(o3)}")

    let o4 = CountOut()
    let bos4 = BufferedOutputStream(MultiOutputStream([o4]), 64)
    bos4.write("F1".toArray())
    bos4.flush()
    check("cl-flush-through-multi", contentOf(o4) == "[70,49]",
        "after=${contentOf(o4)} dstFlushes=${o4.flushes}")


    let i5 = CountIn("EE".toArray())
    let bis5 = BufferedInputStream(i5, 4)
    let _ = drain(bis5, 4)
    bis5.close()
    check("cl-bis-close-src", i5.isClosed(), "closed=${i5.isClosed()}")

    let ca6 = CountIn("AA".toArray())
    let cb6 = CountIn("BB".toArray())
    let ch6 = ChainedInputStream([ca6, cb6])
    let got6 = drain(ch6, 4)
    check("cl-chained-drain", showBytes(got6) == "[65,65,66,66]", showBytes(got6))
    ca6.close()
    cb6.close()
    check("cl-chained-manual-close", ca6.isClosed() && cb6.isClosed(),
        "ca=${ca6.isClosed()} cb=${cb6.isClosed()}")

    let ca7 = CountIn("CC".toArray())
    let cb7 = CountIn("DD".toArray())
    let bis7 = BufferedInputStream(ChainedInputStream([ca7, cb7]), 4)
    let got7 = drain(bis7, 4)
    check("cl-bis-chained-drain", showBytes(got7) == "[67,67,68,68]", showBytes(got7))
    ca7.close()
    cb7.close()

    return failures
}

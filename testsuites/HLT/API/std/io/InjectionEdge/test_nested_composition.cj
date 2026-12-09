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

func strOfN(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func drainN(s: InputStream): Array<Byte> {
    var acc = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(64, repeat: 0)
        let k = s.read(b)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(b[i])
        }
    }
    acc.toArray()
}

main(): Int64 {
    let a1 = ByteBuffer()
    let a2 = ByteBuffer()
    let a3 = ByteBuffer()
    let inner = MultiOutputStream([a1, a2])
    let outer = MultiOutputStream([inner, a3])
    outer.write("NEST".toArray())
    outer.flush()
    check("nest-multi-multi", strOfN(readToEnd(a1)) == "NEST" &&
        strOfN(readToEnd(a2)) == "NEST" && strOfN(readToEnd(a3)) == "NEST", "")

    let inner2 = ChainedInputStream([ByteBuffer("ab".toArray()), ByteBuffer("cd".toArray())])
    let outer2 = ChainedInputStream([inner2, ByteBuffer("ef".toArray())])
    let got2 = strOfN(drainN(outer2))
    check("nest-chained-chained", got2 == "abcdef", "got=${got2}")

    let bis = BufferedInputStream(
        ChainedInputStream([ByteBuffer("gh".toArray()), ByteBuffer("ij".toArray())]), 3)
    check("nest-bis-over-chained", strOfN(drainN(bis)) == "ghij", "")

    let b1 = ByteBuffer()
    let b2 = ByteBuffer()
    let bos = BufferedOutputStream(MultiOutputStream([b1, b2]), 3)
    bos.write("hi".toArray())
    bos.flush()
    check("nest-bos-over-multi", strOfN(readToEnd(b1)) == "hi" && strOfN(readToEnd(b2)) == "hi", "")

    let c1 = ByteBuffer()
    let c2 = ByteBuffer()
    let bos1 = BufferedOutputStream(c1, 64)
    let bos2 = BufferedOutputStream(c2, 64)
    let multi = MultiOutputStream([bos1, bos2])
    multi.write("jk".toArray())
    multi.flush()
    check("nest-multi-of-bos-flush", strOfN(readToEnd(c1)) == "jk" && strOfN(readToEnd(c2)) == "jk", "")

    let d1 = ByteBuffer()
    let d2 = ByteBuffer()
    let d3 = ByteBuffer()
    let lvl2 = MultiOutputStream([d1, d2])
    let lvl1 = MultiOutputStream([lvl2, d3])
    let lvl0 = MultiOutputStream([lvl1])
    lvl0.write("deep".toArray())
    lvl0.flush()
    check("nest-multi-3level", strOfN(readToEnd(d1)) == "deep" &&
        strOfN(readToEnd(d2)) == "deep" && strOfN(readToEnd(d3)) == "deep", "")

    var many = ArrayList<ByteBuffer>()
    for (_ in 0..10000) {
        many.add(ByteBuffer("x".toArray()))
    }
    let ch10k = ChainedInputStream(many.toArray())
    let got10k = drainN(ch10k)
    check("nest-chained-10k", got10k.size == 10000, "len=${got10k.size}")
    obs("nest-chained-10k-content", "all-x=${got10k.size > 0 && got10k[0] == 120 && got10k[9999] == 120}")

    let mixed = ChainedInputStream([
        BufferedInputStream(ByteBuffer("buf-".toArray()), 2),
        ByteBuffer("plain".toArray())
    ])
    check("nest-mixed-elements", strOfN(drainN(mixed)) == "buf-plain", "")

    return failures
}

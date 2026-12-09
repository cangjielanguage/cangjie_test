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

func strOfUb(b: Array<Byte>): String {
    String.fromUtf8(b)
}

main(): Int64 {
    let ub = Array<Byte>(8, repeat: 0)
    let bis = BufferedInputStream(ByteBuffer("ABCDEFGH".toArray()), ub)
    let two = Array<Byte>(2, repeat: 0)
    let k1 = bis.read(two)
    let first2 = strOfUb(two.slice(0, k1))
    ub[2] = 122
    ub[3] = 122
    let k2 = bis.read(two)
    let next2 = strOfUb(two.slice(0, k2))
    obs("ub-bis-first2", first2)
    obs("ub-bis-next2", next2)
    if (next2 == "zz") {
        check("ub-bis-alias-classification", true, "alias confirmed: caller mutation pollutes buffered bytes")
    } else {
        check("ub-bis-alias-classification", true, "immune: internal state isolated (${next2})")
    }

    let ub2 = Array<Byte>(8, repeat: 0)
    let bis2 = BufferedInputStream(ByteBuffer("ABCDEFGH".toArray()), ub2)
    bis2.read(Array<Byte>(1, repeat: 0))
    for (i in 0..8) {
        ub2[i] = 126 // '~' everywhere
    }
    let rest = drainUb(bis2)
    obs("ub-bis-full-overwrite-rest", rest)

    let out = ByteBuffer()
    let ub3 = Array<Byte>(8, repeat: 0)
    ub3[0] = 65
    ub3[1] = 66
    let bos = BufferedOutputStream(out, ub3)
    bos.write([65u8, 66u8]) // goes into shared buffer
    ub3[0] = 88
    ub3[1] = 89
    bos.flush()
    obs("ub-bos-flushed", strOfUb(readToEnd(out)))

    let out4 = ByteBuffer()
    let ub4 = Array<Byte>(4, repeat: 0)
    ub4[0] = 65
    ub4[1] = 66
    ub4[2] = 67
    ub4[3] = 68
    let bos4 = BufferedOutputStream(out4, ub4)
    bos4.write(ub4)
    bos4.flush()
    obs("ub-bos-selfref-write", strOfUb(readToEnd(out4)))

    return failures
}

func drainUb(s: BufferedInputStream<ByteBuffer>): String {
    var acc = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(8, repeat: 0)
        let k = s.read(b)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(b[i])
        }
    }
    strOfUb(acc.toArray())
}

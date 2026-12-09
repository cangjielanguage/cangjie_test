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
    let bb1 = ByteBuffer("ABCDEFGH".toArray())
    let bis1 = BufferedInputStream(bb1, 4)
    var seekRet: Int64 = -999
    var rem: Int64 = -999
    try {
        seekRet = bis1.seek(SeekPosition.Begin(100))
        rem = bis1.remainLength
    } catch (e: Exception) {
        obs("bis-seek-past-eof-exception", "THROW|${e.message}")
    }
    check("redBisSeekPastEofRemainNotNegative", seekRet >= 0 && seekRet <= 8 && rem >= 0,
        "seekRet=${seekRet} remain=${rem} (corruption shape = seekRet=100 remain=-92)")

    let bb2 = ByteBuffer("ABCDEFGH".toArray())
    let bis2 = BufferedInputStream(bb2, 4)
    var d2 = "THROW"
    var k2: Int64 = -1
    try {
        let _ = bis2.seek(SeekPosition.Begin(100))
        let buf = Array<Byte>(4, repeat: 0)
        k2 = bis2.read(buf)
        d2 = "OK"
    } catch (e: Exception) {
        d2 = "THROW|${e.message}"
    }
    check("redBisReadAfterSeekPastEofReturnsZero", d2 == "OK" && k2 == 0,
        "${d2} read=${k2} (leak shape = THROW Invalid argument 'copyLen' ... '-92')")

    let bb3 = ByteBuffer("ABCDEFGH".toArray())
    let bis3 = BufferedInputStream(bb3, 4)
    var d3 = "THROW"
    var got3 = ArrayList<Byte>()
    try {
        let p = bis3.seek(SeekPosition.Begin(2))
        if (p != 2) {
            d3 = "SEEK-RET-${p}"
        } else {
            let arr = drain(bis3, 4)
            for (b in arr) {
                got3.add(b)
            }
            d3 = "OK"
        }
    } catch (e: Exception) {
        d3 = "THROW|${e.message}"
    }
    var exp3 = ArrayList<Byte>()
    for (b in "CDEFGH".toArray()) {
        exp3.add(b)
    }
    var eq3 = got3.size == exp3.size
    if (eq3) {
        for (i in 0..got3.size) {
            if (got3[i] != exp3[i]) {
                eq3 = false
            }
        }
    }
    check("greenBisSeekInRangeReadsRest", d3 == "OK" && eq3,
        "${d3} got=${got3.size}B")

    return failures
}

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


func probe(body: () -> Unit): String {
    try { body(); return "NO-THROW" } catch (e: Exception) { return e.toString() }
}

main(): Int64 {
    let back = ByteBuffer(20)
    let out = BufferedOutputStream(back, 2)
    for (i in 1..=5) { out.write([UInt8(i)]) }
    let r = probe { out.flush() }
    let _ = back.seek(SeekPosition.Begin(0))
    let b = Array<UInt8>(10, repeat: 0)
    let got = back.read(b)
    var s = ""
    for (i in 0..got) { s += "${b[i]}," }
    println("flush=${r} underlying=[${s}] got=${got}")
    if (r != "NO-THROW") { println("FAIL: flush threw"); return 1 }
    if (got == 5 && b[0] == 1 && b[1] == 2 && b[2] == 3 && b[3] == 4 && b[4] == 5) {
        println("PASS: all 5 bytes delivered")
        return 0
    }
    println("FAIL: byte(s) lost — got ${got}, want 5")
    return 1
}

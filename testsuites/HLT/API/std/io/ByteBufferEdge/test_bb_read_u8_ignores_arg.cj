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
    let n = ByteBuffer(10)
    n.write([10, 20, 30])
    let r1 = n.read(UInt8(99))
    let p1 = n.position
    let r2 = n.read(UInt8(0))
    let p2 = n.position
    println("read(U8(99))=${r1} pos=${p1} read(U8(0))=${r2} pos=${p2}")
    if (r1 == 1 && p1 == 1 && r2 == 1 && p2 == 2) {
        println("FAIL: argument ignored — every call consumes exactly 1 byte (99 and 0 identical)")
        return 1
    }
    println("PASS: argument honored")
    return 0
}

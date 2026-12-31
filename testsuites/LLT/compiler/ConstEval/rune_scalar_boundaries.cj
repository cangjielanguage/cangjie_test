// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

func convert(n: UInt32): Rune { Rune(n) }
let LOW = convert(0xD7FFu32)
let HIGH = convert(0xE000u32)
let MAX = convert(0x10FFFFu32)
main(): Int64 {
    if (UInt32(LOW) != 0xD7FF || UInt32(HIGH) != 0xE000 || UInt32(MAX) != 0x10FFFF) { return 1 }
    for (n in [0xD800u32, 0xDFFFu32, 0x110000u32]) {
        try { let _ = Rune(n); return 2 } catch (_: OverflowException) {}
    }
    return 0
}

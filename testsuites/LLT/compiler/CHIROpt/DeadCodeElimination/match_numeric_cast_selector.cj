// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %output

main(): Int64 {
    let unsigned = match (UInt64(5.9)) { case 5 => 1; case _ => 0 }
    let signed = match (Int64(-5.9)) { case -5 => 2; case _ => 0 }
    let narrow = match (Int8(5.9)) { case 5 => 4; case _ => 0 }
    let single = match (UInt64(5.9f32)) { case 5 => 8; case _ => 0 }
    let branch = match (UInt64(5.9)) { case 2 | 5 => 16; case _ => 0 }
    if (unsigned + signed + narrow + single + branch != 31) { return 1 }
    return 0
}

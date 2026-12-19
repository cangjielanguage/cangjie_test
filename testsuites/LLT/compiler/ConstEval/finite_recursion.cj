// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

const func sum(n: Int64): Int64 {
    if (n == 0) { 0 } else { n + sum(n - 1) }
}
const X = sum(2000)
const Y = sum(20000)
main(): Int64 { if (X == 2001000 && Y == 200010000) { 0 } else { 1 } }

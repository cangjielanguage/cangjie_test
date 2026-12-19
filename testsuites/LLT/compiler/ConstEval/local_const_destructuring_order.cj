// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

func nested(): ((Int64, Int64), (Int64, Int64)) {
    const (a, b) = ((1, 2), (3, 4))
    const t: ((Int64, Int64), (Int64, Int64)) = (a, b)
    return t
}
func chain(): Int64 {
    const (a, (b, c)) = (5, (6, 7))
    const total = a + b + c
    const twice = total * 2
    return twice
}
main(): Int64 {
    let r = nested()
    if (r[0][0] != 1 || r[0][1] != 2 || r[1][0] != 3 || r[1][1] != 4) { return 1 }
    if (chain() != 36) { return 2 }
    return 0
}

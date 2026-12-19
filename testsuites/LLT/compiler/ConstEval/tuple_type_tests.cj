// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

const func checkIs(x: Any): Bool { x is (Int64, Int64) }
const func checkWrong(x: Any): Bool { x is (Int64, String) }
const func checkAs(x: Any): Int64 {
    match (x as (Int64, Int64)) { case Some(t) => t[0] + t[1]; case None => 0 }
}
const func checkMatch(x: Any): Int64 {
    match (x) { case _: (Int64, Int64) => 1; case _ => 0 }
}
const C_IS = checkIs((1, 2))
const C_WRONG = checkWrong((1, 2))
const C_AS = checkAs((1, 2))
const C_MATCH = checkMatch((1, 2))
main(): Int64 {
    if (!C_IS || C_WRONG || C_AS != 3 || C_MATCH != 1) { return 1 }
    if (C_IS != checkIs((1, 2)) || C_AS != checkAs((1, 2))) { return 2 }
    return 0
}

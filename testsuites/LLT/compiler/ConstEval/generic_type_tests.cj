// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

const func check<T>(x: Any): Bool { x is T }
const INTEGER = check<Int64>(1)
const STRING = check<String>(1)
const TUPLE = check<(Int64, Int64)>((1, 2))
main(): Int64 { if (INTEGER && !STRING && TUPLE) { 0 } else { 1 } }

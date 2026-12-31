// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

let arr: VArray<Int64, $3> = [1, 2, 3]
let n: Int64 = arr.size
var m: Int64 = arr.size
let empty: VArray<Int64, $0> = []
let zero: Int64 = empty.size
class C {
    public static let fixed = arr.size
    public static var mutable = arr.size
}
main(): Int64 {
    if (n != 3 || m != 3 || zero != 0 || C.fixed != 3 || C.mutable != 3) { return 1 }
    m = 5
    return if (m == 5) { 0 } else { 2 }
}

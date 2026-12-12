// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
OK Int64=42
res=42
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
OK Int64=42
res=42
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
OK Int64=42
res=42
*/

func outer(): Int64 {
    var depth = 0
    func goo<T>(a: Option<T>): Int64 {
        depth += 1
        if (depth == 1) {
            return goo<Int64>(Some(42))
        }
        match (a) {
            case Some(v) =>
                if (v is String) {
                    let s = (v as String).getOrThrow()
                    println("BUG! Int64 treated as String: ${s}")
                    return s.size
                }
                if (v is Int64) {
                    let n = (v as Int64).getOrThrow()
                    println("OK Int64=${n}")
                    return n
                }
                return -2
            case None => return -1
        }
    }
    return goo<String>(Some("hello"))
}

main(): Int64 {
    let r = outer()
    println("res=${r}")
    return 0
}

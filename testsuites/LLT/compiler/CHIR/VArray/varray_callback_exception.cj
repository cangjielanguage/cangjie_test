// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
CAUGHT
caught=true
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
CAUGHT
caught=true
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
CAUGHT
caught=true
*/

main() {
    var caught = false
    try {
        let v = VArray<Int64, $4>({ i =>
            if (i == 2) {
                throw Exception("boom")
            }
            i
        })
        println(v[0])
    } catch (e: Exception) {
        caught = true
        println("CAUGHT")
    }
    println("caught=${caught}")
}

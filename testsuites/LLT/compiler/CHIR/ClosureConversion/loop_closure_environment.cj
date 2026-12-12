// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler --experimental --enable-local-mode -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
0,1,2
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
0,1,2
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
0,1,2
*/

public class LocalObj {
    public var v: Int64
    public exclave init(this @ local!, v: Int64) { this.v = v }
}

func makeClosures(): Array<() -> Int64> {
    let dummy = LocalObj(0) @ local!
    let arr = Array<() -> Int64>(3, repeat: { => -1 })
    var i = 0
    while (i < 3) {
        let cap = i + dummy.v
        arr[i] = { => cap }
        i++
    }
    return arr
}

main() {
    let fs = makeClosures()
    println("${fs[0]()},${fs[1]()},${fs[2]()}")
}

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler --experimental --enable-local-mode -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
19
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
19
*/
// EXEC: %compiler --experimental --enable-local-mode -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
19
*/

open class Base {
    public open func make(s: String @ local?): (() -> Int64) @ local? {
        exclave {
            { => s.size }
        }
    }
}
class Sub <: Base {
    public override func make(s: String @ local?): (() -> Int64) @ local? {
        exclave {
            { => s.size + 1 }
        }
    }
}
@OverflowWrapping
func pick(arr: Array<Base>, i: Int64): Base { arr[i] }
func run(b: Base) {
    let localS = String("hello_local_closure") @ local!
    let f = b.make(localS)
    println(f())
}
main(args: Array<String>) {
    let arr: Array<Base> = [Base(), Sub()]
    let idx = if (args.size > 100) { 1 } else { 0 }
    run(pick(arr, idx))
}

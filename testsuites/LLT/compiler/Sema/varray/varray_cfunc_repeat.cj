// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan res 3 5
// ASSERT: scan 5 7
// ASSERT: scan size=3

foreign func labs(x: Int64): Int64
foreign func abs(x: Int32): Int32

main(): Int64 {
    let va = VArray<CFunc<(Int64) -> Int64>, $2>(repeat: labs)
    unsafe { println("res ${va[0](3)} ${va[1](-5)}") }
    let a = VArray<CFunc<(Int32) -> Int32>, $2>(repeat: abs)
    unsafe { println("${a[0](-5)} ${a[1](-7)}") }
    let noop: CFunc<() -> Unit> = {=> ()}
    let handlers = VArray<CFunc<() -> Unit>, $3>(repeat: noop)
    unsafe { handlers[0](); handlers[2]() }
    println("size=${handlers.size}")
    0
}

/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan PASS-F-19

// TC-LMSPEC-F-19: An external @local! VArray element write with an external right side compiles
// Intent: For arr @ local! with non-Copyable T, the category-match rule admits an external array written with an external right-hand side: this.arr[0] = d inside a this @ local! method (both sides external) must compile and run. A regression that rejects this category-matched write turns this case red.
// Steps:
//   1. Declare: the external-array element write rule (external left, external right) inside a this @ local! method.
//   2. Trigger: class W with arr: VArray<B, $2> and setElem(this @ local!, d: B @ local!) { this.arr[0] = d }; the method body is the surface under test; main prints the pass marker.
//   3. Assert: the run prints PASS-F-19.

struct B { var v: Int64 = 0 }
class W {
    var arr: VArray<B, $2>
    init(this @ local!, a: VArray<B, $2> @ local!) {
        exclave { this.arr = a }
    }
    func setElem(this @ local!, d: B @ local!) {
        this.arr[0] = d
    }
}
main(): Int64 {
    println("PASS-F-19")
    0
}


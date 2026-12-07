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
// ASSERT: scan PASS-F-51

// TC-LMSPEC-F-51: Lambda capture of @local? non-Copyable and @local! Copyable variables
// Intent: A lambda capturing a @local? non-Copyable variable is legal (the whole lambda becomes @local?); capturing a Copyable @local! Int64 is exempt from the prohibition and the lambda stays ~local, fitting a plain () -> Unit slot. A regression in either arm turns this case red.
// Steps:
//   1. Declare: the lambda-capture rule with the Copyable exemption; the body runs both captures.
//   2. Trigger: f1(bq: B @local?) builds g = { => bq.show() } and calls g() (prints B0); f2(i: Int64 @local!) builds h: () -> Unit = { => println("N${i}") } and calls h() (prints N5).
//   3. Assert: the run prints B0, N5 and PASS-F-51.

class B {
    var v: Int64 = 0
    func show(this @local?): Unit { println("B${this.v}") }
}
func f1(bq: B @local?) {
    let g = { => bq.show() }
    g()
}
func f2(i: Int64 @local!) {
    let h: () -> Unit = { => println("N${i}") }
    h()
}
main(): Int64 {
    let b: B @local? = B()
    f1(b)
    let j: Int64 @local! = 5
    f2(j)
    println("PASS-F-51")
    0
}


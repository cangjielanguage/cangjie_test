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
// ASSERT: scan LMSPEC-A-08-PASS
// ASSERT: scan-not LMSPEC-A-08-FAIL

// TC-LMSPEC-A-08: Default mode ~a — unlabeled legacy code stays legal and interops with ~local positions
// Intent: Pin that a program written without any modal annotation (generic class, array literal, interpolation, plain functions and globals) compiles and runs unchanged under the local-mode flag, and that unlabeled values flow into and out of explicitly ~local positions; any rejection or wrong value turns the case red.
// Steps:
//   1. Declare: unlabeled generic Box<T>, id(s: String), global g: Int64, mix(a: String, b: String @ ~local): String @ ~local; assertion by equality over results.
//   2. Trigger: let a = "hello", b: String = a, Box<Int64>(1), [1, 2, 3], mix(a, b).
//   3. Assert: scan LMSPEC-A-08-PASS; scan-not LMSPEC-A-08-FAIL — b=="hello", bx.v==1, g==42, id(a)=="hello", m=="hellohello", arr.size==3.

class Box<T> {
    var v: T
    init(v: T) { this.v = v }
}
func id(s: String): String { s }
var g: Int64 = 42
func mix(a: String, b: String @ ~local): String @ ~local {
    let c: String = a
    let d = b
    return "${c}${d}"
}
main(): Int64 {
    let a = "hello"
    let b: String = a
    let bx = Box<Int64>(1)
    let arr = [1, 2, 3]
    let m = mix(a, b)
    let ok = b == "hello" && bx.v == 1 && g == 42 && id(a) == "hello" && m == "hellohello" && arr.size == 3
    if (ok) {
        println("LMSPEC-A-08-PASS")
    } else {
        println("LMSPEC-A-08-FAIL")
    }
    0
}

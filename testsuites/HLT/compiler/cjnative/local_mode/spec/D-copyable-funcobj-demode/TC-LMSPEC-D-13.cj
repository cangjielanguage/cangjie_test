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
// ASSERT: scan PASS_D13_DEMODE_WRAPPER

// TC-LMSPEC-D-13: The Demode wrapper type hides a ~local element inside a local! array
// Intent: Pin that Demode<KC> with three constructor modes supports Array<Demode<KC>> @ local!, its demode field writes and reads as KC @ ~local regardless of the wrapper's own mode, and elements write back into the array; rejection or a lost value turns the case red.
// Steps:
//   1. Declare: struct Demode<T> with a demode var content and ~local/local!/local? ctors taking T @ ~local; assertion by field reads after write and element write-back.
//   2. Trigger: arr of two Demode(g) @ local!, d.content = g, w = d.content, arr[0] = d, r = arr[1].content.
//   3. Assert: scan PASS_D13_DEMODE_WRAPPER; sum r must be 84 else FAIL_D13 prints.

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

struct Demode<T> {          // the demode wrapper: content is always ~local
    demode var content: T
    init(this @ ~local, x: T @ ~local) { this.content = x }
    init(this @ local!, x: T @ ~local) { exclave { this.content = x } }
    init(this @ local?, x: T @ ~local) { exclave { this.content = x } }
}

func f(g: KC @ ~local): Int64 {
    let arr: Array<Demode<KC>> @ local! = [Demode(g) @ local!, Demode(g) @ local!]
    var d: Demode<KC> @ local! = arr[0]
    d.content = g                     // demode field write: g is KC @ ~local
    let w: KC @ ~local = d.content    // content reads as KC @ ~local
    arr[0] = d                        // element written back into the local array
    let r: KC @ ~local = arr[1].content
    println("PASS_D13_DEMODE_WRAPPER")
    return r.id + w.id
}

main(): Int64 {
    let g = KC(42)
    let r = f(g)
    if (r != 84) { println("FAIL_D13 r=${r}") }
    0
}

/* SCAN
PASS_D13_DEMODE_WRAPPER
*/

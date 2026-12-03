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
// ASSERT: scan PASS_D08_LOCALQ_ALIAS

// TC-LMSPEC-D-08: A local? alias of a local! value may be captured by a @ local? function object
// Intent: Pin that z: T @ local? = x (x local!) is a legal alias whose capture by a @ local? lambda or nested function compiles and evaluates, for both a class value and the string-literal form; rejection or wrong value turns the case red.
// Steps:
//   1. Declare: fClass capturing z: KC @ local? and fString capturing z: String @ local?; assertion by both call results.
//   2. Trigger: f3: (() -> Int64) @ local? = { => z.id } returning 1; the string form returning "hi".
//   3. Assert: scan PASS_D08_LOCALQ_ALIAS; scan "1 hi".

class KC {
    let id: Int64
    init(this @ ~local, n: Int64) { this.id = n }
    init(this @ local!, n: Int64) { exclave { this.id = n } }
}

func fClass(): Int64 {
    let x: KC @ local! = KC(1) @ local!
    let z: KC @ local? = x              // local? alias of a local! value: legal submode
    let f3: (() -> Int64) @ local? = { => z.id }   // captures the local? alias, so the object is @ local?
    return f3()
}

func fString(): String @ ~local {      // the literal string form
    let x: String @ local! = "abc"
    let y: String @ ~local = "hi"
    let z: String @ local? = x
    let f3: (() -> String @ ~local) @ local? = { =>
        let _ = z
        y
    }
    return f3()
}

main(): Int64 {
    let a = fClass()
    let s = fString()
    if (a == 1 && s == "hi") {
        println("PASS_D08_LOCALQ_ALIAS ${a} ${s}")
    } else {
        println("FAIL_D08 ${a} ${s}")
    }
    0
}

/* SCAN
PASS_D08_LOCALQ_ALIAS 1 hi
*/

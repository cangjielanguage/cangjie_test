/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan expected ';' or '<NL>', found '!'

// gc-issue-1286-tilde-bang-spelling-rejected: the illegal mode spelling @~local! is a compile error
// The mode grammar has no TILDE modeAxis NOT production, so @~local! must not parse; it must be
// rejected instead of silently accepted as @local!. Failure signal: if the mode-specifier parser
// starts swallowing the illegal spelling again, the constructor demand for a local! this is silently
// satisfied and this case turns red.
// Steps:
//   1. Declare: class C whose only constructor demands this @ local!, written in the class body.
//   2. Trigger: let c = C(7) @~local! in main carries the illegal qualifier spelling.
//   3. Assert: compilation fails with the parse diagnostic "expected ';' or '<NL>', found '!'" (parse stage); mapped to the EXEC-PIPE-1 scan line.
class C {
    var x: Int64
    init(this @ local!, v: Int64) {
        exclave {
            x = v
        }
    }
}

main(): Int64 {
    let c = C(7) @~local!
    println("GC1286=${c.x}")
    0
}

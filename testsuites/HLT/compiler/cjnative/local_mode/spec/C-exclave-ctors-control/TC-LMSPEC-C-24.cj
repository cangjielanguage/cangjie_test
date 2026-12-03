/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output 2>&1 | compare %f
// ASSERT: scan mismatched types

// TC-LMSPEC-C-24: An exclave block's ~local tail value is rejected at a local! return slot
// Intent: Pin that the exclave tail rule requires the block's last expression type to be a subtype of the return type, and ~local and local! are sibling degrees (neither is a submode of the other), so a ~local tail value cannot return into a T @local! slot; acceptance turns this case red.
// Steps:
//   1. Declare: tailTilde(sink: R @local!): R @local! with exclave { let r: R @~local = R(8); r }.
//   2. Trigger: compile the exclave tail return.
//   3. Assert: compile must fail, scan "mismatched types" reported at the tail expression.

class R {
    var v: Int64
    init(this @ ~local, t: Int64) { this.v = t }
    init(this @ local!, t: Int64) { exclave { this.v = t } }
}

func tailTilde(sink: R @local!): R @local! {
    exclave {
        let r: R @~local = R(8)
        r
    }
}

main(): Int64 { 0 }

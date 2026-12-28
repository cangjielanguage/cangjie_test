// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %diag_json %f -o %output 2>&1 | compare %f

public enum OpenE { Only(Int64) | ... }
enum ClosedE { Single(Int64) }

main() {
    let e = OpenE.Only(42)
    let Only(x) = e
    for (Only(y) in [e]) {
        println(x + y)
    }
    let (Only(z), _) = (e, 1)
    let Single(v) = ClosedE.Single(1)
    println(z + v)
}

// ASSERT: scan-2 sema_pattern_can_not_be_assigned
// ASSERT: scan-1 sema_forin_pattern_must_be_irrefutable
// ASSERT: scan "Errors": 3,

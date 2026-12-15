// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// Assignments in functions not called during initialization are pre-registered conservatively.
var cb: () -> Int64 = { => 42 }
let g = cb()

main() {
    cb = { => g }
    cb()
}

// ASSERT: scan global/static variable 'g' is used before initialization during initializing 'g'
// ASSERT: scan 1 error generated

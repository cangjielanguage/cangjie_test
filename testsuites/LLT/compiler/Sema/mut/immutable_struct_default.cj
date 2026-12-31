// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-2 error: cannot use mutable function on immutable value
// ASSERT: scan 2 errors generated

interface I { mut func bump(): Unit {} }
struct S <: I {}

func concrete(): Unit {
    let s = S()
    s.bump()
}

func generic<T>(item: T): Unit where T <: I {
    item.bump()
}

main() {}

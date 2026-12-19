// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -Woff unused -o %output
// ASSERT: scan-1 error: types Int64 and Int8 of the two branches of this 'if' expression mismatch
// ASSERT: scan-1 error: types Float64 and Float32 of the two branches of this 'if' expression mismatch

func plain<T>(f: Any, b: T): T { b }

func check(b: Bool) {
    let small: Int8 = 7
    let single: Float32 = 7.0
    let _ = plain({ => if (b) { 1 } else { small } }, b)
    let _ = plain({ => if (b) { 1.0 } else { single } }, b)
}

main() { check(true) }

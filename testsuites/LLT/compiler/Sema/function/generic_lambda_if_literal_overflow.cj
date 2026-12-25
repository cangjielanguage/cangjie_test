// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -Woff unused -o %output
// ASSERT: scan-1 error: the number '9223372036854775808' exceeds the value range of type 'Int64'

func plain<T>(f: Any, b: T): T { b }

func check(b: Bool) {
    let value: Int64 = 7
    let _ = plain({ => if (b) { 9223372036854775808 } else { value } }, b)
}

main() { check(true) }

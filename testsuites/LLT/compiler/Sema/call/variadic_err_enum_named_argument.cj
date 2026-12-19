// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

func f<T>(x: Int64, arr: Array<T>, flag!: Bool = false) {
    println(x)
    println(arr.size)
    println(flag)
}

main() {
    f(1, None, flag: true)
}

// ASSERT: scan-1 error: generic type should be used with type argument
// ASSERT: scan-1 ==> variadic_err_enum_named_argument.cj:16:10:
// ASSERT: scan-1 1 error generated, 1 error printed.

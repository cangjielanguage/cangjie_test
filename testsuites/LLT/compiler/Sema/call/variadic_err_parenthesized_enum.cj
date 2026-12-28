// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

func f<T>(arr: Array<T>) { println(arr.size) }

main() {
    f((None))
    f(((None)))
    f(((Option.None)))
}

// ASSERT: scan-3 error: generic type should be used with type argument
// ASSERT: scan-1 variadic_err_parenthesized_enum.cj:12:8:
// ASSERT: scan-1 variadic_err_parenthesized_enum.cj:13:9:
// ASSERT: scan-1 variadic_err_parenthesized_enum.cj:14:9:
// ASSERT: scan-1 3 errors generated, 3 errors printed.

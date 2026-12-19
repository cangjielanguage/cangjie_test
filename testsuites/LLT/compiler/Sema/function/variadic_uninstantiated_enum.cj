// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output
// ASSERT: scan-1 error: generic type should be used with type argument

func f<T>(arr: Array<T>) {
    println(arr.size)
}

main(): Int64 {
    f(None)
    0
}

// ASSERT: scan-1 ==> variadic_uninstantiated_enum.cj:15:7:
// ASSERT: scan-1 1 error generated, 1 error printed.

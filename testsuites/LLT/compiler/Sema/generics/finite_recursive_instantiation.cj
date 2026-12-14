// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %enableO2 %cmp_opt %f -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan unchanged=7
// ASSERT: scan fixed=7

// An unchanged first argument must not hide a change to the second.
func unchanged<T, U>(n: Int64): Int64 {
    if (n > 0) { return unchanged<T, String>(n - 1) }
    if ("hello" is U) { return 7 }
    return 9
}

// The concrete tuple contains Bool but does not depend on U.
func fixed<U>(n: Int64): Int64 {
    if (n > 0) { return fixed<(Bool, Bool)>(n - 1) }
    if ((true, false) is U) { return 7 }
    return 9
}

main() {
    println("unchanged=${unchanged<Int64, Bool>(1)}")
    println("fixed=${fixed<Bool>(1)}")
}

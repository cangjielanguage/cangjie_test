// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler -O0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 -g %f -o %output 2>&1 | compare %f
// ASSERT: scan array index is out of bounds
// ASSERT: scan-not Internal error
// ASSERT: scan-not core dumped

func read(values: VArray<VArray<Int64, $2>, $2>, outer: Int64): Int64 {
    var inner: Int64 = 2
    values[outer][inner]
}
main() {}

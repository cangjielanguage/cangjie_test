// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler -O0 -Woff unused --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 -Woff unused --diagnostic-format=noColor %f -o %output 2>&1 | compare %f O2
// EXEC-PIPE-1: %compiler -O2 -g -Woff unused --diagnostic-format=noColor %f -o %output 2>&1 | compare %f O2
// ASSERT: scan NegativeArraySizeException
// ASSERT: scan-not Internal error
// ASSERT: scan-not Assertion
// ASSERT: scan-not core dumped

package std.core.bchir_negative_array

import std.core.rawArrayAllocate

@ConstSafe
const func allocate(size: Int64): Int64 {
    try {
        let values = rawArrayAllocate<Int64>(size)
        size
    } catch (_: Exception) {
        0
    }
}

const result = allocate(-1)
main() { println(result) }

// ASSERT: scan const_try_raw_array_negative_size.cj:22:22:
// Optimized modes may report the inlined call site; O0 must retain the allocation position.

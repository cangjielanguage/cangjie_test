// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler --experimental --enable-local-mode -O0 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler --experimental --enable-local-mode -O2 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler --experimental --enable-local-mode -O2 -g --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// ASSERT: scan ['InterpretIntrinsic'] unsupported 'INTRINSIC1'
// ASSERT: scan-not Internal error
// ASSERT: scan-not Assertion
// ASSERT: scan-not core dumped

package std.core.bchir_unsupported_array_clone

import std.core.{arrayClone, intrinsicRefEqRawArray, rawArrayAllocate}

// Array clone has one auxiliary type operand. An exception-form clone must
// report the interpreter's unsupported-intrinsic diagnostic without an ICE.
@ConstSafe
const func unsupported(): Bool {
    try {
        let source = rawArrayAllocate<Int64>(0)
        let cloned = arrayClone<Int64>(source)
        intrinsicRefEqRawArray<Int64>(source, cloned)
    } catch (_: Exception) {
        false
    }
}

const result = unsupported()
main() { println(result) }

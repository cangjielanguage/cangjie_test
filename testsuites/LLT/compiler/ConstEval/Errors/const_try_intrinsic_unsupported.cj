// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler -O0 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 -g --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// ASSERT: scan ['InterpretIntrinsic'] unsupported 'INTRINSIC0'
// ASSERT: scan-not Internal error
// ASSERT: scan-not Assertion
// ASSERT: scan-not core dumped

package std.core.bchir_unsupported_intrinsic

// ConstSafe allows the call to reach BCHIR. An unsupported intrinsic must
// produce its normal diagnostic even when it carries an exception successor.
@ConstSafe
const func unsupported(): Int64 {
    try {
        unsafe { zeroValue<Int64>() }
    } catch (_: Exception) {
        -1
    }
}

const result = unsupported()
main() { println(result) }

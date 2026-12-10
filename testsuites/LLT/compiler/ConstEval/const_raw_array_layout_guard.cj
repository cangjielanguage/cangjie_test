// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: sourceFile/raw_array_layout_guard_plugin.cj
// EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager raw_array_layout_guard_plugin.cj --output-type=dylib -o libraw_array_layout_guard.%dylib_suffix
// EXEC-PIPE: %set_stdx_path %compiler -O0 --output-type=staticlib --diagnostic-format=noColor --plugin=./libraw_array_layout_guard.%dylib_suffix %f -o %output 2>&1 | compare %f
// EXEC-PIPE: %set_stdx_path %compiler -O2 --output-type=staticlib --diagnostic-format=noColor --plugin=./libraw_array_layout_guard.%dylib_suffix %f -o %output 2>&1 | compare %f
// EXEC-PIPE: %set_stdx_path %compiler -O2 -g --output-type=staticlib --diagnostic-format=noColor --plugin=./libraw_array_layout_guard.%dylib_suffix %f -o %output 2>&1 | compare %f
// ASSERT: scan-not error:
// ASSERT: scan-not Internal error
// ASSERT: scan-not Assertion
// ASSERT: scan-not core dumped

// This is malformed CHIR supplied through the plugin API. The guard abandons
// constant evaluation before writing the literal, then permits runtime fallback.
// Compile only: the deliberately inconsistent generated code must not be run.
package std.core.bchir_raw_array_layout_guard

@ConstSafe
const func literalForGuard(value: Int64): Int64 {
    try {
        let values = [value, value + 1]
        values[0]
    } catch (_: Exception) {
        -1
    }
}

const result = literalForGuard(3)

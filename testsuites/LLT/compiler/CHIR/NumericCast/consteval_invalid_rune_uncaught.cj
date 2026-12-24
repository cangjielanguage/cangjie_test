// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: numeric_cast_plugin.cj
// EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager numeric_cast_plugin.cj --output-type=dylib -o libnumeric_cast_plugin.%dylib_suffix
// RUN-EXEC-PIPE-1: %set_stdx_path %compiler %cmp_opt -O0 -Woff unused %f --plugin=./libnumeric_cast_plugin.%dylib_suffix 2>&1 | compare %f
// RUN-EXEC-PIPE-1: %set_stdx_path %compiler %cmp_opt -O2 -Woff unused %f --plugin=./libnumeric_cast_plugin.%dylib_suffix 2>&1 | compare %f
// ASSERT: scan an exception was thrown while evaluating constant
// ASSERT: scan-not core dumped
// ASSERT: scan-not stack trace

const func cast_float_rune(value: Float64): Rune { r'\0' }

// An invalid scalar without a handler also fails constant evaluation.
const INVALID_RUNE = cast_float_rune(55296.0)
main() { let _ = INVALID_RUNE }

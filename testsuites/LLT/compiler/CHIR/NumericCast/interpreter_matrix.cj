// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// TIMEOUT: 600
// DEPENDENCE: numeric_cast_plugin.cj generate_matrix.py
// EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager numeric_cast_plugin.cj --output-type=dylib -o libnumeric_cast_plugin.%dylib_suffix
// EXEC: %python generate_matrix.py interpreter_generated.cj --const
// EXEC: %set_stdx_path %compiler %cmp_opt -Woff unused interpreter_generated.cj --plugin=./libnumeric_cast_plugin.%dylib_suffix -o interpreter_o0
// RUN-EXEC-PIPE-0: %run interpreter_o0
// EXEC: %set_stdx_path %compiler %cmp_opt %enableO2 -Woff unused interpreter_generated.cj --plugin=./libnumeric_cast_plugin.%dylib_suffix -o interpreter_o2
// RUN-EXEC-PIPE-0: %run interpreter_o2

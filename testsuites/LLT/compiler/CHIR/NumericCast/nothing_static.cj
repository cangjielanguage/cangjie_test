// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: numeric_cast_plugin.cj check_nothing_static.py
// EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager numeric_cast_plugin.cj --output-type=dylib -o libnumeric_cast_plugin.%dylib_suffix
// EXEC: %set_stdx_path %compiler %cmp_opt -Woff unused --dump-chir %f --plugin=./libnumeric_cast_plugin.%dylib_suffix -o nothing_o0
// EXEC: %python check_nothing_static.py "nothing_o0_CHIR/[0-9]*_PLUGIN.chirtxt" "nothing_o0_CHIR/[0-9]*_NothingTypeExprElimination.chirtxt"
// RUN-EXEC-PIPE-0: %run nothing_o0
// EXEC: %set_stdx_path %compiler %cmp_opt %enableO2 -Woff unused %f --plugin=./libnumeric_cast_plugin.%dylib_suffix -o nothing_o2
// RUN-EXEC-PIPE-0: %run nothing_o2

class Holder {}

// Nothing sources are valid before elimination, including conversions to nonnumeric types.
func static_nothing_class(value: Nothing): Holder { Holder() }
func static_nothing_tuple(value: Nothing): (Int32, Bool) { (0, false) }
func static_nothing_function(value: Nothing): () -> Int64 { { => 0 } }

main() { return 0 }

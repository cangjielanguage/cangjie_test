// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: mylib.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt mylib.cj -o mylib.%middle
// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

import mylib

class Valid <: mylib.I {}
func direct(x: mylib.A<Int64>): Unit {}
func nested(x: mylib.NX<Int64>): Unit {}
func valid(x: mylib.NX<Valid>): Unit {}

// ASSERT: scan-2 sema_generic_type_argument_not_match_constraint
// ASSERT: scan "Errors": 2

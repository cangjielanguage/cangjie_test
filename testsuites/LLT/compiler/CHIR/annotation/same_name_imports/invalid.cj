// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: types.cj functions.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt types.cj -o libtypes.%lib_extension
// EXEC: %compiler %cmp_opt %compile_lib_opt functions.cj -o libfunctions.%lib_extension
// EXEC-PIPE-1: %compiler %cmp_opt %compile_lib_opt %f 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt %disableReflection %compile_lib_opt %f 2>&1 | compare %f
// ASSERT: scan-1 error: '@Tag' not applicable to type
// ASSERT: scan-1 error: '@Tag' not applicable to global function
// ASSERT: scan-2 error: '@Tag' not applicable to global variable

import types.Tag
import functions.Tag as FunctionTag

@FunctionTag
public class Item {}

@Tag
public func read() {}

@FunctionTag
public let data = 1

@FunctionTag
public let (left, right) = (1, 2)

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: types.cj functions.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt types.cj -o libtypes.%lib_extension
// EXEC: %compiler %cmp_opt %compile_lib_opt functions.cj -o libfunctions.%lib_extension
// EXEC: %compiler %cmp_opt %compile_lib_opt %f -o libvalid.%lib_extension
// EXEC: %compiler %cmp_opt %disableReflection %compile_lib_opt %f -o libvalid.%lib_extension

import types.Tag
import functions.Tag as FunctionTag

@Tag
public class Item {}

@FunctionTag
public func read() {}

@Tag
public let data = 1

@Tag
public let (left, right) = (1, 2)

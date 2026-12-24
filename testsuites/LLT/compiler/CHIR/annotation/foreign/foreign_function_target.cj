// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// Issue #2170: local foreign declarations must enforce custom annotation targets.
// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused -O0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused -O2 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused --disable-reflection %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused --experimental --incremental-compile %f -o %output 2>&1 | compare %f

@Annotation[target: [Type]]
public class TypeOnly { public const init() {} }

// Match ordinary global-function target checking for a local foreign declaration.
@TypeOnly
foreign func cfun(x: Int32): Int32

@TypeOnly
func ordinary(x: Int32): Int32 { x }

main() {}

// ASSERT: scan-2 error: '@TypeOnly' not applicable to global function
// ASSERT: scan 2 errors generated

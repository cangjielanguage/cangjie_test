// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL 0
// ERRCHECK: %compiler %cmp_opt --experimental --cj-pct --test-only %f -o %output

// The implicit import of the package under test has no source positions.
// Without a PCT import path, report the missing packages instead of crashing
// while remapping the implicit std.sync import.
package std.sync

@Test
func t() {}

// ASSERT: scan-1 error: can not find package 'stdx.unittest.concurrent'
// ASSERT: scan-1 error: can not find package 'stdx.unittest.sync'
// ASSERT: scan-1 2 errors generated, 2 errors printed.
// ASSERT: scan-not Internal Compiler Error

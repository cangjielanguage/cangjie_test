// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: p_list.cj r_list.cj a.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt p_list.cj -o p.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt r_list.cj -o r.%middle
// EXEC-PIPE-1: %compiler %cmp_opt %compile_lib_opt a.cj %f -o q.%middle 2>&1 | compare %f
// ASSERT: regex extend member 'f' is not allowed to shadow members of 'extend ArrayList'

package q
import std.collection.ArrayList
import p.JP
import r.JR

main(): Int64 { 0 }

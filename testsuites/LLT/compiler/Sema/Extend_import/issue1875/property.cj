// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: p.cj r.cj a.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt p.cj -o p.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt r.cj -o r.%middle
// EXEC-PIPE-1: %compiler %cmp_opt p.%middle r.%middle a.cj %f -o %output 2>&1 | compare %f
// ASSERT: regex extend member 'g' is not allowed to shadow members of 'extend Int64'

package q
import p.IP
import r.IR

main(): Int64 { 1.g }

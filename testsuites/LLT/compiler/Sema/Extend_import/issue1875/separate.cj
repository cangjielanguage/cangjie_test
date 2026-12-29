// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: p.cj r.cj a_private.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt p.cj -o p.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt r.cj -o r.%middle
// EXEC: %compiler %cmp_opt p.%middle r.%middle a_private.cj %f -o %output

package q
import r.IR

main(): Int64 { first() + 1.g }

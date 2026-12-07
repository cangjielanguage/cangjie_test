// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %n.%suffix  2>&1 | compare %f

import std.time.DayOfWeek

extend DayOfWeek <: Equatable<DayOfWeek> {}

main() {
    return 0
}

/* SCAN
error: interface 'Interface-Equatable<Enum-DayOfWeek>' has been implemented by 'Enum-DayOfWeek', please remove it
  ==> extend_duplicate_interfaces9.cj:11:21:
   | 
11 | extend DayOfWeek <: Equatable<DayOfWeek> {}
   |                     ^^^^^^^^^^^^^^^^^^^^ 
   | 

1 error generated, 1 error printed.
*/

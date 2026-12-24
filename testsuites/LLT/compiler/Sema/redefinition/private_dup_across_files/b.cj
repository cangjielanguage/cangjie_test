// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ./a.cj
// EXEC-PIPE-1: %compiler %cmp_opt a.cj %f -o %output 2>&1 | compare %f

private let x = 2
private let x = 3

private class K {}

private class K {}

main(): Int64 {
    0
}

/* SCAN
error: redefinition of declaration 'x'
  ==> b.cj:11:13:
   | 
11 | private let x = 3
   |             ^ 
   | 
note: 'x' is previously declared here
  ==> b.cj:10:13:
   | 
10 | private let x = 2
   |             ^ 
   | 

error: redefinition of declaration 'K'
  ==> b.cj:15:15:
   | 
15 | private class K {}
   |               ^ 
   | 
note: 'K' is previously declared here
  ==> b.cj:13:15:
   | 
13 | private class K {}
   |               ^ 
   | 

2 errors generated, 2 errors printed.
*/

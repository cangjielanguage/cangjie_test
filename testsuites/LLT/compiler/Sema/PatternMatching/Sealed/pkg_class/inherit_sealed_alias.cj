// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ./pkga.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt pkga.cj -o pkga.%middle
// ERRCHECK: %compiler %cmp_opt pkga.%middle %f -o %output

import pkga.*

type Alias = A

class C <: Alias {}

main() {}

/* SCAN
error: cannot inherit imported 'sealed' class 'A'
  ==> inherit_sealed_alias.cj:15:7:
   | 
15 | class C <: Alias {}
   |       ^    ~~~~~ sealed class declared in package 'pkga'
   | 

1 error generated, 1 error printed.
*/

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC:%frontendCompiler %typecheck %cmp_opt %f 2>&1 | sed "s/ *$//" | compare %f

interface I { func f(): Int64 { 42 } }
abstract class B <: I {}
abstract class C <: B { public override func f(): Int64 }
main() {}
/* SCAN
error: cannot override implemented interface function 'f' with abstract function
  ==> interface_default_indirect_override.cj:11:25:
   |
11 | abstract class C <: B { public override func f(): Int64 }
   |                         ^
   |
note: cannot override non-abstract member in interface 'I'
 ==> interface_default_indirect_override.cj:9:15:
  |
9 | interface I { func f(): Int64 { 42 } }
  |               ^^^^^^^^^^^^^^^^^^^^^^
  |

1 error generated, 1 error printed.
*/

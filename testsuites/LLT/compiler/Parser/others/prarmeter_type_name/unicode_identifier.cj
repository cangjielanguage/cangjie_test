// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %frontendCompiler %cmp_opt %f

func f(x: (类型: Int64, 类型: Int64)) {}
main() {}

/* SCAN
error: duplicated type parameter name: '类型'
 ==> unicode_identifier.cj:9:27:
  | 
9 | func f(x: (类型: Int64, 类型: Int64)) {}
  |            ~~~~         ^^^^ duplicated type parameter name
  |            |
  |            previous one is here
  | 

1 error generated, 1 error printed.
*/

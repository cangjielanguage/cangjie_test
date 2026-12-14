// ERRCHECK:%frontendCompiler %cmp_opt %f

interface I {
    let _ = 1
}

extend Int64 {
    let _ = 2
}

enum E {
    let _ = 3
}

main(): Int64 {
    0
}

/* SCAN
error: unexpected variable declaration in interface body
 ==> pattern_decl_in_interface_extend.cj:4:5:
  | 
3 | interface I {
  | ~~~~~~~~~ in interface
4 |     let _ = 1
  |     ^^^ unexpected variable declaration
  | 

error: unexpected variable declaration in extend body
 ==> pattern_decl_in_interface_extend.cj:8:5:
  | 
7 | extend Int64 {
  | ~~~~~~ in extend
8 |     let _ = 2
  |     ^^^ unexpected variable declaration
  | 

error: expected a enum value name at beginning of enum body, found keyword 'let'
  ==> pattern_decl_in_interface_extend.cj:12:5:
   | 
11 | enum E {
   |        ~ at beginning of enum body
12 |     let _ = 3
   |     ^^^ expected a enum value name here
   | 
help: you could escape keyword as a enum value name using '`':
   | 
12 |     `let` _ = 3
   |     ~~~~~ 
   | 

3 errors generated, 3 errors printed.
*/

// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information

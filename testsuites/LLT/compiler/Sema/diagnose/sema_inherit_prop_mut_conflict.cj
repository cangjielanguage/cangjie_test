// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff all %f 2>&1 | compare %f

interface ReadOnly { prop value: Int64 }
interface Writable { mut prop value: Int64 }
interface ReadDefault { prop value: Int64 { get() { 1 } } }
interface WriteDefault { mut prop value: Int64 { get() { 2 } set(_) {} } }

class Reader <: Writable & ReadDefault {}
interface Writer <: ReadOnly & WriteDefault {}

func read<T>(x: T) where T <: Writable & ReadDefault {}
func write<T>(x: T) where T <: ReadOnly & WriteDefault {}

main() {}

/* SCAN
error: inherited property 'value' has conflicting 'mut' modifiers
  ==> sema_inherit_prop_mut_conflict.cj:14:7:
   | 
14 | class Reader <: Writable & ReadDefault {}
   |       ^^^^^^ 
   | 
note: read-only property declared here
  ==> sema_inherit_prop_mut_conflict.cj:11:30:
   | 
11 | interface ReadDefault { prop value: Int64 { get() { 1 } } }
   |                              ^^^^^ 
   | 
note: mutable property declared here
  ==> sema_inherit_prop_mut_conflict.cj:10:31:
   | 
10 | interface Writable { mut prop value: Int64 }
   |                               ^^^^^ 
   | 

error: inherited property 'value' has conflicting 'mut' modifiers
  ==> sema_inherit_prop_mut_conflict.cj:15:11:
   | 
15 | interface Writer <: ReadOnly & WriteDefault {}
   |           ^^^^^^ 
   | 
note: mutable property declared here
  ==> sema_inherit_prop_mut_conflict.cj:12:35:
   | 
12 | interface WriteDefault { mut prop value: Int64 { get() { 2 } set(_) {} } }
   |                                   ^^^^^ 
   | 
note: read-only property declared here
 ==> sema_inherit_prop_mut_conflict.cj:9:27:
  | 
9 | interface ReadOnly { prop value: Int64 }
  |                           ^^^^^ 
  | 

error: inherited property 'value' has conflicting 'mut' modifiers
  ==> sema_inherit_prop_mut_conflict.cj:17:20:
   | 
17 | func read<T>(x: T) where T <: Writable & ReadDefault {}
   |                    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
note: read-only property declared here
  ==> sema_inherit_prop_mut_conflict.cj:11:30:
   | 
11 | interface ReadDefault { prop value: Int64 { get() { 1 } } }
   |                              ^^^^^ 
   | 
note: mutable property declared here
  ==> sema_inherit_prop_mut_conflict.cj:10:31:
   | 
10 | interface Writable { mut prop value: Int64 }
   |                               ^^^^^ 
   | 

error: inherited property 'value' has conflicting 'mut' modifiers
  ==> sema_inherit_prop_mut_conflict.cj:18:21:
   | 
18 | func write<T>(x: T) where T <: ReadOnly & WriteDefault {}
   |                     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
note: mutable property declared here
  ==> sema_inherit_prop_mut_conflict.cj:12:35:
   | 
12 | interface WriteDefault { mut prop value: Int64 { get() { 2 } set(_) {} } }
   |                                   ^^^^^ 
   | 
note: read-only property declared here
 ==> sema_inherit_prop_mut_conflict.cj:9:27:
  | 
9 | interface ReadOnly { prop value: Int64 }
  |                           ^^^^^ 
  | 

4 errors generated, 4 errors printed.
*/

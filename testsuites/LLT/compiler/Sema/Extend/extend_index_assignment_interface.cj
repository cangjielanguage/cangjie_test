// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface ISet {
    operator func [](i: Int64, value!: Int64): Unit {}
}

interface IInherited <: ISet {}

type IAlias = IInherited
type IntAlias = Int32

extend Int64 <: ISet {}
extend IntAlias <: IAlias {}
extend UInt64 <: ISet {}
extend Float64 <: ISet {}
extend Bool <: ISet {}
extend Unit <: ISet {}
extend Nothing <: ISet {}
extend Rune <: IInherited {}
extend String <: IInherited {}
extend<T> Range<T> <: IAlias {}

main() {}

/* SCAN
error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:18:1:
   | 
18 | extend Int64 <: ISet {}
   | ^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:19:1:
   | 
19 | extend IntAlias <: IAlias {}
   | ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:20:1:
   | 
20 | extend UInt64 <: ISet {}
   | ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:21:1:
   | 
21 | extend Float64 <: ISet {}
   | ^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:22:1:
   | 
22 | extend Bool <: ISet {}
   | ^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:23:1:
   | 
23 | extend Unit <: ISet {}
   | ^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:24:1:
   | 
24 | extend Nothing <: ISet {}
   | ^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:25:1:
   | 
25 | extend Rune <: IInherited {}
   | ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:26:1:
   | 
26 | extend String <: IInherited {}
   | ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

error: interface 'ISet' is not able to be extended
  ==> extend_index_assignment_interface.cj:27:1:
   | 
27 | extend<T> Range<T> <: IAlias {}
   | ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: interface 'ISet' contains index assignment operator '[]'

10 errors generated, 10 errors printed.
*/

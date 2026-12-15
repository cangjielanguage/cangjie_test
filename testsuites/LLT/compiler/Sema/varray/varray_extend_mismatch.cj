// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: varray_extend.pkg.cj
// EXEC-PIPE-1: %compiler %cmp_opt %f varray_extend.pkg.cj -o %output 2>&1 | compare %f

package varray_extension

main() {
    let v = VArray<Int64, $4>(repeat: 0)
    v.foo()
    let other = VArray<Bool, $2>(repeat: false)
    other.foo()
    let signed = VArray<Int64, $2>(repeat: 0)
    signed.unsignedOnly()
    let unsigned = VArray<UInt64, $2>(repeat: 0)
    unsigned.foo()
}

/* SCAN
error: undeclared identifier 'foo'
  ==> varray_extend_mismatch.cj:14:7:
   | 
14 |     v.foo()
   |       ^^^ 
   | 

error: undeclared identifier 'foo'
  ==> varray_extend_mismatch.cj:16:11:
   | 
16 |     other.foo()
   |           ^^^ 
   | 

error: undeclared identifier 'unsignedOnly'
  ==> varray_extend_mismatch.cj:18:12:
   | 
18 |     signed.unsignedOnly()
   |            ^^^^^^^^^^^^ 
   | 

error: undeclared identifier 'foo'
  ==> varray_extend_mismatch.cj:20:14:
   | 
20 |     unsigned.foo()
   |              ^^^ 
   | 

4 errors generated, 4 errors printed.
*/

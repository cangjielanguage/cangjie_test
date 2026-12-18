// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %cmp_opt -Woff all %f 2>&1 | compare %f

interface Item {}
class Box <: Item {}
struct Value <: Item {}

class Holder {
    var optional: Option<Box>
    var item: Item
    exclave init(this @local!, opt: Option<Box> @local!, obj: Item @local!) {
        optional = opt
        item = obj
    }
}

func assign(h: Holder @local!, box: Box @local!, value: Value @local!) {
    h.optional = box
    h.item = value
    h.item = box
}

main() {}

/* SCAN
error: cannot assign external @local! expression to expression of 'external Enum-Option<Class-Box> @local!' type
  ==> sema_bad_local_assignment.cj:23:5:
   | 
23 |     h.optional = box
   |     ^^^^^^^^^^^^^^^^ 
   | 
   # note: implicitly wrapping the value in 'Some' creates an internal value in the current region

error: cannot assign external @local! expression to expression of 'external Interface-Item @local!' type
  ==> sema_bad_local_assignment.cj:24:5:
   | 
24 |     h.item = value
   |     ^^^^^^^^^^^^^^ 
   | 
   # note: implicit interface boxing creates an internal value in the current region

2 errors generated, 2 errors printed.
*/

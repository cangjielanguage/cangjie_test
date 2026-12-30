// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

struct S {
    var f: Int64 = 0
}

struct T {
    var s = S()
}

class C {
    prop p: S {
        get() {
            S()
        }
    }
}

func getS(): S {
    return S()
}

func makeVArray(): VArray<Int64, $2> {
    return [1, 2]
}

main(): Int64 {
    let s = S()
    (s).f++
    ((s)).f--
    let t = T()
    (t).s.f++
    (getS()).f++
    let v: VArray<Int64, $3> = [1, 2, 3]
    (v)[0]++
    var nested: VArray<VArray<Int64, $2>, $2> = [[1, 2], [3, 4]]
    (nested[0])[0]++
    (makeVArray())[0]++
    let c = C()
    (c.p).f++
    return 0
}

/* SCAN
error: cannot assign to immutable value
  ==> paren_receiver_field_inc.cj:35:5:
   | 
35 |     (s).f++
   |     ^^^^^^^ 
   | 
note: variable 's' is immutable
  ==> paren_receiver_field_inc.cj:34:9:
   | 
34 |     let s = S()
   |         ^ 
   | 

error: cannot assign to immutable value
  ==> paren_receiver_field_inc.cj:36:5:
   | 
36 |     ((s)).f--
   |     ^^^^^^^^^ 
   | 
note: variable 's' is immutable
  ==> paren_receiver_field_inc.cj:34:9:
   | 
34 |     let s = S()
   |         ^ 
   | 

error: cannot assign to immutable value
  ==> paren_receiver_field_inc.cj:38:5:
   | 
38 |     (t).s.f++
   |     ^^^^^^^^^ 
   | 
note: variable 't' is immutable
  ==> paren_receiver_field_inc.cj:37:9:
   | 
37 |     let t = T()
   |         ^ 
   | 

error: cannot assign to immutable value
  ==> paren_receiver_field_inc.cj:39:5:
   | 
39 |     (getS()).f++
   |     ^^^^^^^^^^^^ 
   | 
note: function call returns immutable value
  ==> paren_receiver_field_inc.cj:39:6:
   | 
39 |     (getS()).f++
   |      ^^^^^^ 
   | 

error: cannot assign to immutable value
  ==> paren_receiver_field_inc.cj:41:5:
   | 
41 |     (v)[0]++
   |     ^^^^^^^^ 
   | 
note: variable 'v' is immutable
  ==> paren_receiver_field_inc.cj:40:9:
   | 
40 |     let v: VArray<Int64, $3> = [1, 2, 3]
   |         ^ 
   | 

error: cannot assign to immutable value
  ==> paren_receiver_field_inc.cj:43:5:
   | 
43 |     (nested[0])[0]++
   |     ^^^^^^^^^^^^^^^^ 
   | 

error: cannot assign to immutable value
  ==> paren_receiver_field_inc.cj:44:5:
   | 
44 |     (makeVArray())[0]++
   |     ^^^^^^^^^^^^^^^^^^^ 
   | 
note: function call returns immutable value
  ==> paren_receiver_field_inc.cj:44:6:
   | 
44 |     (makeVArray())[0]++
   |      ^^^^^^^^^^^^ 
   | 

error: cannot assign to immutable value
  ==> paren_receiver_field_inc.cj:46:5:
   | 
46 |     (c.p).f++
   |     ^^^^^^^^^ 
   | 
note: property 'p' is immutable
  ==> paren_receiver_field_inc.cj:18:10:
   | 
18 |     prop p: S {
   |          ^ 
   | 

8 errors generated, 8 errors printed.
*/

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

struct S {
    var v: Int64 = 5
    mut func a(): Int64 { return v * 10 }
    mut func b(): Int64 {
        let c: () -> Int64 = a
        var d = a
        let e = this.a
        take(a)
        return 0
    }
}

func take(f: () -> Int64): Int64 { 0 }

main(): Int64 {
    var s = S()
    s.b()
    return 0
}

/* SCAN
error: mutable function 'a' cannot be used alone as reference
  ==> record_mut_invalid_21.cj:13:30:
   | 
13 |         let c: () -> Int64 = a
   |                              ^ 
   | 
note: 'a' is a mutable funciton
  ==> record_mut_invalid_21.cj:11:14:
   | 
11 |     mut func a(): Int64 { return v * 10 }
   |              ^ 
   | 

error: mutable function 'a' cannot be used alone as reference
  ==> record_mut_invalid_21.cj:14:17:
   | 
14 |         var d = a
   |                 ^ 
   | 
note: 'a' is a mutable funciton
  ==> record_mut_invalid_21.cj:11:14:
   | 
11 |     mut func a(): Int64 { return v * 10 }
   |              ^ 
   | 

error: mutable function 'a' cannot be used alone as reference
  ==> record_mut_invalid_21.cj:15:22:
   | 
15 |         let e = this.a
   |                      ^ 
   | 
note: 'a' is a mutable funciton
  ==> record_mut_invalid_21.cj:11:14:
   | 
11 |     mut func a(): Int64 { return v * 10 }
   |              ^ 
   | 

error: mutable function 'a' cannot be used alone as reference
  ==> record_mut_invalid_21.cj:16:14:
   | 
16 |         take(a)
   |              ^ 
   | 
note: 'a' is a mutable funciton
  ==> record_mut_invalid_21.cj:11:14:
   | 
11 |     mut func a(): Int64 { return v * 10 }
   |              ^ 
   | 

4 errors generated, 4 errors printed.
*/

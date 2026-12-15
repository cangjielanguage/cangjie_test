// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

main(): Int64 {
    var va: VArray<Int64, $4>
    va[0] = 1
    return 0
}

func conditional(flag: Bool) {
    var va: VArray<Int64, $4>
    if (flag) { va = [0, 0, 0, 0] }
    va[0] = 1
}

class Holder {
    var va: VArray<Int64, $4>
    init() {
        va[0] = 1
        va = [0, 0, 0, 0]
    }
}

/* SCAN
error: variable 'va' is used before initialization
  ==> varray_subscript_uninitialized.cj:11:5:
   | 
11 |     va[0] = 1
   |     ^ 
   | 

error: variable 'va' is used before initialization
  ==> varray_subscript_uninitialized.cj:18:5:
   | 
18 |     va[0] = 1
   |     ^ 
   | 
   # note: we detected variable 'va' is assigned in line 17, but in runtime, these codes might not be executed.

error: variable 'va' is used before initialization
  ==> varray_subscript_uninitialized.cj:24:9:
   | 
24 |         va[0] = 1
   |         ^ 
   | 

3 errors generated, 3 errors printed.
*/

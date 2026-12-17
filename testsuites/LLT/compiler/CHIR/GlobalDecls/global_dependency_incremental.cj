// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: %n.txt
// EXEC: %cjc -j1 --experimental --incremental-compile %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
5,7
*/
// EXEC: %cpfile %n.txt %f
// EXEC: %cjc -j1 --experimental --incremental-compile %f -o %output
// EXEC-PIPE: cat .cached/*.log | compare %f --assert_flag=ASSERT_INCR
// ASSERT_INCR: scan incremental compilation triggered
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
9,7
*/

// Reuse cached functions while changing a global initializer. The constructor
// reaches a source-imported Object.init that has no dependency entry. Check the
// new initializer value and an unchanged global after incremental compilation.
open class Box {
    open public func value(): Int64 { 5 }
}

class UpdatedBox <: Box {
    public func value(): Int64 { 9 }
}

var box: Box = Box()
var unchanged = 7

main() {
    println("${box.value()},${unchanged}")
}

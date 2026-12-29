// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj ../Cache/Incr.expect ../Cache/NoChange.expect
// EXEC: %cpfile %n.old.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt -Woff unused %n.src.cj %f -o %output
// EXEC: %cpfile %n.new.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt -Woff unused %n.src.cj %f -o %output
// EXEC: cat .cached/*.log | compare Incr.expect
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %incrementalCompile %cmp_opt -Woff unused %n.src.cj %f -o %output
// EXEC: cat .cached/*.log | compare NoChange.expect

package p
main() {
    let v = makeTuple()
    println("nested=${v is ((Int64, Int64), Int64)} flat=${v is (Int64, Int64, Int64)}")
}

// ASSERT: scan nested=false flat=true

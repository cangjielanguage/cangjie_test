// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj ../Cache/NoChange.expect ../Cache/Incr.expect %n.scope.txt
// EXEC: %cpfile %n.old.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt -O2 -j1 %n.src.cj %f -o %output
// EXEC: %cpfile %n.new.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt -O2 -j1 %n.src.cj %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: cat .cached/*.log | compare Incr.expect
// EXEC: cat .cached/*.log | compare %n.scope.txt
// EXEC: %compiler %incrementalCompile %cmp_opt -O2 -j1 %n.src.cj %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: cat .cached/*.log | compare NoChange.expect

package p
main() {
    if (let Some(x) <- (C() as I)) { println(x.f()) } else { println(0) }
    if (let Some(x) <- (D() as J)) { println(x.g()) } else { println(1) }
}

// ASSERT: scan 0
// ASSERT: scan 7

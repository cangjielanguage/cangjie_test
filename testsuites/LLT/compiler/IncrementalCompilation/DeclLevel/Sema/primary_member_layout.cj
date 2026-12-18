// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj ../Cache/Incr.expect ../Cache/NoChange.expect
// EXEC: %cpfile %n.old.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: %cpfile %n.new.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %f -o %output
// EXEC: cat .cached/*.log | compare Incr.expect
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: %cpfile %n.old.cj %n.src.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %incrementalCompile %cmp_opt %n.src.cj %f -o %output
// EXEC: cat .cached/*.log | compare NoChange.expect

public struct Outer {
    public Outer(public var s: Inner, public var tail: Int64) {}
}
public func mkOuter(): Outer { Outer(Inner(), 99) }
public class Holder {
    public var o: Outer = mkOuter()
    public var after: Int64 = 777
}
public class PrimaryHolder {
    public PrimaryHolder(public var s: Inner, public var tail: Int64) {}
}
main() {
    let h = Holder()
    let c = PrimaryHolder(Inner(), 555)
    println("${h.o.tail},${h.after},${c.tail}")
}

// ASSERT: scan 99,777,555

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.py
// EXEC: %compiler %incrementalCompile %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args > %n.actual
// EXEC: %python %n.py %n.actual 1
// EXEC: %compiler %incrementalCompile %cmp_opt --disable-reflection %f -o %output
// EXEC: %run %run_opt %output %run_args > %n.actual
// EXEC: %python %n.py %n.actual 0
// EXEC: %compiler %incrementalCompile %cmp_opt --disable-reflection %f -o %output
// EXEC: %run %run_opt %output %run_args > %n.actual
// EXEC: %python %n.py %n.actual 0
// EXEC: %compiler %incrementalCompile %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args > %n.actual
// EXEC: %python %n.py %n.actual 1
// EXEC: %compiler %incrementalCompile %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args > %n.actual
// EXEC: %python %n.py %n.actual 1

import std.reflect.*
public class Foo {
    public var x: Int64 = 1
    public func bar(): Int64 { 42 }
}
main() {
    let ci = ClassTypeInfo.of(Foo())
    println(ci.instanceFunctions.size)
}

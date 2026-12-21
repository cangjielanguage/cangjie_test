// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args

interface A { mut prop p: Int64 }
interface B { prop p: Int64 }
interface ReadDefault { prop p: Int64 { get() { 1 } } }
interface WriteDefault { mut prop p: Int64 { get() { 2 } set(_) {} } }

class Reader <: B & ReadDefault {}
class Writer <: A & WriteDefault {}

func constrained<T>(value: T) where T <: A & WriteDefault {}

main(): Int64 {
    constrained(Writer())
    let reader: B = Reader()
    let writer: A = Writer()
    writer.p = 3
    if (reader.p != 1 || writer.p != 2) { return 1 }
    0
}

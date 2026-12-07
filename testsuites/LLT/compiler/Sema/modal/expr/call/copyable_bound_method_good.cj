// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.

// EXEC: %compiler %local %f -o %output

struct S <: Copyable {
    let value: Int64
    init(this @local!) { exclave { value = 9 } }
    func get(this @~local): Int64 { value }
    func bind(this @local!): Int64 { let f = get; f() }
}
main() {
    let s = S() @local!
    let f = s.get
    let g: () -> Int64 = s.get
    println(f())
    println(g())
    println(s.bind())
}

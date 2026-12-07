// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
// EXEC: %compiler %local %f -o %output

interface I { func get(this @ local!): Int64 }
struct S <: I & Copyable {
    public let v: Int64
    public init(v: Int64) { this.v = v }
    public init(this @ local!, v: Int64) {
        exclave { this.v = v }
    }
    public func get(this @ local!): Int64 { return this.v }
}
class C {
    var x: I
    init() {
        x = S(1)
    }
    init(this @ local!) {
        exclave { x = S(-1) @local! }
    }
}

main() {
    let s = S(42)
    let s2 = S(42) @local!
    let s3: S @local? = S(42)
    let c = C()
    c.x = S(42)
    c.x = s
    c.x = s2
    c.x = s3

    let c2 = C() @local!
    c2.x = s
    c2.x = s2
    c2.x = s3

    let a: Array<I> = [S(0)]
    a[0] = s
    a[0] = s2
    a[0] = s3

    let a2: Array<I> @local! = [S(0) @local!]
    a2[0] = s
    a2[0] = s2
    a2[0] = s3
}

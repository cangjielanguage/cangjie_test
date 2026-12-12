// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package foo

public class C {
    public var a: Int64 = 1
    private var p1: Int64 = 0x1111
    private var p2: Int64 = 0x2222
    private var p3: Int64 = 0x3333
    private var p4: Int64 = 0x4444
    private var p5: Int64 = 0x5555
    private var p6: Int64 = 0x6666
    private var p7: Int64 = 0x7777
    private var p8: Int64 = 0x8888
    public init() {}
    public func sum(): Int64 { a + p1 + p2 + p3 + p4 + p5 + p6 + p7 + p8 }
}

@Frozen
public func make(): C { C() }

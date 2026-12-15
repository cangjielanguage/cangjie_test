// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// A lambda stored in a member variable is analyzed when the member is called.
class Box {
    public var v: Int64 = 42
}

class Holder {
    public var f: () -> Int64 = { => 0 }
}

let h = Holder()
let g1 = initMember()
var g2 = Box()

func initMember(): Int64 {
    h.f = { => g2.v }
    h.f()
}

// An assigned member lambda which is never called is not analyzed.
class UnusedHolder {
    public var f: () -> Int64 = { => 0 }
}

let hu = UnusedHolder()
let g3 = initUnused()
var g4 = Box()

func initUnused(): Int64 {
    hu.f = { => g4.v }
    return 0
}

// Assigned lambdas are pre-registered, so a call visited before the assignment
// still analyzes the assigned lambda.
class OrderHolder {
    public var f: () -> Int64 = { => 0 }
}

let ho = OrderHolder()
let g5 = initOrder()
var g6 = Box()

func initOrder(): Int64 {
    ho.f()
    ho.f = { => g6.v }
    return 0
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan-not 'g4'
// ASSERT: scan global/static variable 'g6' is used before initialization during initializing 'g5'
// ASSERT: scan 2 errors generated

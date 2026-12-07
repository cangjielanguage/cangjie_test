/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan o.f.x = 7
// ASSERT: scan d0.x = 7

// gc-issue-1382-ctor-external-local-arg-uaf: an object graph chained through constructor parameters keeps its members intact
// Intent: Chaining @local! instances through constructor parameters, D into O and O into W, must keep every stored member alive: after f2 rebuilds a W over the same graph and f3 reassigns w2.owner.f, reading o.f.x must still observe 7. A constructor call that quietly adopts an external @local! argument and corrupts the graph turns this case red (o.f.x reads the value of the recycled slot instead).
// Steps:
//   1. Declare: class D/O/W where O stores d: D @ local! and W stores o: O @ local!, all constructors this @ local! under exclave; f3(w2: W @ local!, v2: D @ local!) reassigns w2.owner.f = v2; f2(o: O @ local!) builds W(o) and calls f3.
//   2. Trigger: main builds d0: D @ local! and o = O(d0), calls f2(o), builds w2: D @ local!, writes w2.x = 4242, and prints o.f.x and d0.x.
//   3. Assert: run prints o.f.x = 7 and d0.x = 7; a corrupted o.f.x (observed 4242 through the recycled slot) fails the case.

class D {
    var x: Int64 = 0
    init(this @ local!) { exclave { this.x = 7 } }
}

class O {
    var f: D
    init(this @ local!, d: D @ local!) { exclave { this.f = d } }
}

class W {
    var owner: O
    init(this @ local!, o: O @ local!) { exclave { this.owner = o } }
}

func f3(w2: W @ local!, v2: D @ local!) {
    w2.owner.f = v2
}

func f2(o: O @ local!) {
    let v: D @ local! = D()
    let w: W @ local! = W(o)
    f3(w, v)
}

main(): Int64 {
    let d0: D @ local! = D()
    let o: O @ local! = O(d0)
    f2(o)
    let w2: D @ local! = D()
    w2.x = 4242
    println("o.f.x = ${o.f.x}")
    println("d0.x = ${d0.x}")
    0
}

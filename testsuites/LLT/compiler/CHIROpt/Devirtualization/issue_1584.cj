/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1584: 去虚化装箱后没有写回 mut 接收者.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full rc=3 rs=3 cDirect=3 sDirect=3\n

interface I {
    mut func bump(): Int64
}
struct S <: I {
    var n: Int64 = 1
    public mut func bump(): Int64 { n = n + 1; n }
}
interface Runner {
    mut func run(): Int64
}
class CHolder<T> <: Runner where T <: I {
    var x: T
    init(x: T) { this.x = x }
    public func run(): Int64 {
        x.bump()
        x.bump()
    }
}
struct SHolder<T> <: Runner where T <: I {
    var x: T
    init(x: T) { this.x = x }
    public mut func run(): Int64 {
        x.bump()
        x.bump()
    }
}
main() {
    var rc: Runner = CHolder(S())
    var rs: Runner = SHolder(S())
    let cDirect = CHolder(S())
    var sDirect = SHolder(S())
    println("rc=${rc.run()} rs=${rs.run()} cDirect=${cDirect.run()} sDirect=${sDirect.run()}")
}

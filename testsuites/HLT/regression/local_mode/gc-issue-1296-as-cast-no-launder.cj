/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot assign to member of @local? value of non copy type

// gc-issue-1296-as-cast-no-launder: an as-cast cannot launder an external @local! value into a writable binding
// c as Cell on a Cell @ local! receiver must not produce a binding whose payload member can be written
// with an external local! value, so d.payload = iv inside the match arm is rejected. Failure signal:
// if the as-cast result starts bypassing the mode check again, the assignment compiles, the payload
// value corrupts at runtime and this case turns red.
// Steps:
//   1. Declare: func f(c: Cell @ local!) casting c as Cell and assigning iv (external local!) to d.payload.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot assign to member of @local? value of non copy type outside its constructor and finalizer" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class V {
    public var x: Int64 = 123
    public init(this @ local!) { exclave { x = 111 } }
}
class Cell {
    public var payload: V
    public init(this @ local!) { exclave { payload = V() @ local! } }
}
func f(c: Cell @ local!) {
    let iv = V() @ local!
    let o = c as Cell
    match (o) {
        case Some(d) => d.payload = iv
        case None => ()
    }
}
main(): Int64 {
    let cell: Cell @ local! = Cell() @ local!
    println("BEFORE ${cell.payload.x}")
    f(cell)
    println("AFTER ${cell.payload.x}")
    0
}

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f

class Box {
    var v: VArray<Int64, $1> = [0]
}

struct S {
    var v: VArray<Int64, $3> = [0, 0, 0]
    let box = Box()

    mut func write() {
        this.v[0] = 1
        v[1] += 2
        this.v[2]++
    }

    func writeOther() {
        var other = S()
        other.v[0] = 42
        box.v[0] = other.v[0]
    }
}

main() {
    var s = S()
    s.write()
    s.writeOther()
    println("${s.v[0]},${s.v[1]},${s.v[2]},${s.box.v[0]}")
}

/* SCAN
1,2,1,42
*/

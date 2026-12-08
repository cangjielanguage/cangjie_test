// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Control: the private type is used only inside a private function body, so no
// force-exported declaration mentions it.

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

private class T {
    init() {}
}

private func f(): Int64 {
    let t = T()
    1
}

public func get(): Int64 { 1 }

// SEPARATE-FILE: p/p.cj
// EXEC-0: %compiler %noColor --experimental p/p.cj --common-part-chir=./c/cmp.chir --common-part-cjo=./c/cmp.cjo -o %output
// RUN: %run %output 2>&1 | compare %f
features { os.linux }
package cmp

main(): Unit {
    println(get())
}

/* SCAN
1
*/

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Regression: the private class T is referenced only as a type argument of the
// private generic class Box, which is itself the return type of a member of an
// unnamed extend in a CJMP common part compiled with --output-type=chir. Sema's
// export analysis does not walk the signatures of extend members, so T and Box
// stay internal while the writer still serializes them; the consuming compile
// then aborts while rebuilding the deserialized CHIR (Function::InitBody).

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

private class T { init() {} }
private class Box<U> { init(x: U) {} }

extend Int64 { func boxed(): Box<T> { Box<T>(T()) } }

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

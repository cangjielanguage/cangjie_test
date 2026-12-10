// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Negative case: c/a.cj and c/b.cj take part in one phase-1 invocation and
// therefore form a single CJMP common part. Each file declares a file-scoped
// private class T and exposes it in the signature of a member of an unnamed
// extend, so the writer would have to export two private declarations with the
// same name. That is rejected before any CHIR is produced.

// The first SEPARATE-FILE segment is materialized with an extra newline after
// every line (runner behaviour), so the declaration is reported on line 7 of
// c/a.cj even though it is line 4 in the source below.

// EXEC-PIPE-1: %compiler %noColor --experimental c/a.cj c/b.cj --output-type=chir --output-dir ./c 2>&1 | compare %f
// SEPARATE-FILE: c/a.cj
@NonProduct
features {}
package cmp
private class T {
    init() {}
}
extend Int64 {
    func a(): T { T() }
}
public func get(): Int64 { 1 }

// SEPARATE-FILE: c/b.cj
@NonProduct
features {}
package cmp

private class T {
    init() {}
}

extend Int64 {
    func b(): T { T() }
}

public func get2(): Int64 { 1 }

/* SCAN
error: currently, it is not possible to export two private declarations with the same name
 ==> c/a.cj:7:15:
  | 
7 | private class T {
  |               ^ 
  | 
note: same with private declaration
 ==> c/b.cj:5:15:
  | 
5 | private class T {
  |               ^ 
  | 

1 error generated, 1 error printed.
*/

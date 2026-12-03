/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot pass argument of external @local!

// neg-LMSPEC-F-02: A field read off an external @local! receiver is external and rejected at an @local! parameter
// Intent: With m = local!, e.field on an external receiver is external, so passing that field read to sinkL(c: L @local!) must be rejected. A regression that internalizes the external field read turns this case red.
// Steps:
//   1. Declare: external-receiver field-read externality against the @local! call rule.
//   2. Trigger: bad(w: W @local!) returns sinkL(w.f) with sinkL(c: L @local!); main body empty.
//   3. Assert: compile-time rejection anchored on `cannot pass argument of external @local!` (compile stage).

class L {
    let v: Int64
    init(this @ local!, x: Int64) { exclave { v = x } }
}
class W {
    var f: L
    init(this @ local!, b: L @local!) { exclave { this.f = b } }
}
func sinkL(c: L @local!): Int64 { return c.v }
func bad(w: W @local!): Int64 {
    return sinkL(w.f)
}
main(): Int64 { 0 }


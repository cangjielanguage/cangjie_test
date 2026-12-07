/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot pass argument of external @local! to @local! this parameter
// ASSERT: scan-not ambiguous

// gc-issue-1291-prop-override-order-verdict: property override declaration order does not produce a false ambiguity verdict
// Overriding the local? and local! property pair in C must be judged without an ambiguity verdict; the
// access o.p on a C @ local! receiver is rejected for mode reasons, not because the two overrides are
// ambiguous. Failure signal: if the ambiguity verdict starts depending on the declaration order again,
// the diagnostic becomes an ambiguity error and this case turns red.
// Steps:
//   1. Declare: P declares prop p at both local? and local!, C overrides both in the local?-then-local! order.
//   2. Trigger: func which(o: C @ local!) reads o.p; compile the file.
//   3. Assert: compilation fails with "cannot pass argument of external @local! to @local! this parameter" and the output contains no "ambiguous" (compile stage); mapped to the EXEC-PIPE-1 scan lines.
open class P {
    public open prop p: Int64 @ local? { get() { 777 } }
    public open prop p: Int64 @ local! { get() { 888 } }
}

class C <: P {
    public override prop p: Int64 @ local? { get() { 42 } }
    public override prop p: Int64 @ local! { get() { 43 } }
}

func which(o: C @ local!): Int64 {
    o.p
}

main(): Int64 {
    0
}

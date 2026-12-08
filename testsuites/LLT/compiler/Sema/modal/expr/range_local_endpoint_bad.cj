// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class Endpoint <: Comparable<Endpoint> & Countable<Endpoint> {
    init(this @~local) {}
    init(this @local!) { exclave {} }
    public func compare(that: Endpoint): Ordering { Ordering.EQ }
    public func next(step: Int64): Endpoint { Endpoint() @~local }
    public func position(): Int64 { 0 }
}

main() {
    let start = Endpoint() @local!
    let stop = Endpoint() @local!
    let inferred = start..stop
    let contextual: Range<Endpoint> = Endpoint() @~local .. stop
}

// ASSERT: scan-3 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 3,

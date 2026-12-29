// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: define.cj
// EXEC: %compiler %cmp_macro define.cj
// ERRCHECK: %run_macro %compiler %cmp_opt %diag_json %f -Woff unused -o %output
// ASSERT: scan-1 sema_generic_type_argument_not_match_constraint

import define.Id

public interface Service {
    @Id
    func handle<T, U>(a: T, _: U): Unit where T <: ToString, U <: Hashable
}

public class NotHashable {}

public class Impl <: Service {
    public func handle<T, U>(a: T, _: U): Unit where T <: ToString {
        println("called handle with non-Hashable U: ${a}")
    }
}

main() {
    let s: Service = Impl()
    s.handle<Int64, NotHashable>(42, NotHashable())
}

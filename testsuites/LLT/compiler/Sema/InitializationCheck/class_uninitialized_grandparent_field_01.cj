// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json --error-count-limit=all %f -o %output

open class G {
    var gf: Int64
    private var hidden: Int64
    init() { throw Exception("g") }
}
open class P <: G {
    var pf: Int64
    init() { throw Exception("p") }
}
class C <: P {
    init() { super() }
}

type GrandparentAlias = G
open class ParentViaAlias <: GrandparentAlias {
    init() { throw Exception("p") }
}
class ChildViaAncestorAlias <: ParentViaAlias {
    init() { super() }
}

type ParentAlias = P
class ChildViaParentAlias <: ParentAlias {
    init() {
        super()
        pf = 0
    }
}

open class PrivateGrandparent {
    private var hidden: Int64
    init() { throw Exception("g") }
}
open class PrivateParent <: PrivateGrandparent {
    init() { throw Exception("p") }
}
class PrivateChild <: PrivateParent {
    init() { super() }
}

main(): Int64 { 0 }

// ASSERT: scan-3 "DiagKind": "sema_class_uninitialized_field"
// ASSERT: scan "Errors": 3,

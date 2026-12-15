// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (CJNATIVE) EXEC: %compiler %cmp_opt %f -o %output
// (CJNATIVE) RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// (CJNATIVE) EXEC: %compiler %cmp_opt %f %enableO2 -o %output
// (CJNATIVE) RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// (CJNATIVE) ASSERT: scan value return: false
// (CJNATIVE) ASSERT: scan class return: true
// (CJNATIVE) ASSERT: scan value parameter: false
// (CJNATIVE) ASSERT: scan class parameter: true
// (CJNATIVE) ASSERT: scan function type variance: true
// (CJNATIVE) ASSERT: scan reverse function type variance: false
// (CJNATIVE) ASSERT: scan different function arity: false

import std.reflect.*

interface Marker {}

struct Value <: Marker {}

class Reference <: Marker {}

open class Base {}

class Derived <: Base {}

func returnValue(): Value {
    Value()
}

func returnReference(): Reference {
    Reference()
}

func takesMarker(value: Marker): Bool {
    value is Reference
}

func checkVariance(valueReturn: Any, referenceReturn: Any, markerParameter: Any): Unit {
    println("value return: ${valueReturn is () -> Marker}")
    println("class return: ${referenceReturn is () -> Marker}")
    println("value parameter: ${markerParameter is (Value) -> Bool}")
    println("class parameter: ${markerParameter is (Reference) -> Bool}")
}

main(): Int64 {
    checkVariance(returnValue, returnReference, takesMarker)

    let source = TypeInfo.of<(Base) -> Derived>()
    let target = TypeInfo.of<(Derived) -> Base>()
    let differentArity = TypeInfo.of<(Derived, Derived) -> Base>()
    println("function type variance: ${source.isSubtypeOf(target)}")
    println("reverse function type variance: ${target.isSubtypeOf(source)}")
    println("different function arity: ${source.isSubtypeOf(differentArity)}")
    return 0
}

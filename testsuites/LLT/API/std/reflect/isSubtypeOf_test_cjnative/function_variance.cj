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

interface Marker {}

struct Value <: Marker {}

class Reference <: Marker {}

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
    return 0
}

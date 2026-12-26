// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// Returning from a nested lambda must not mark a throwing constructor initialized.
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %local -O0 %disableFuncInlining %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_UnreachableBlockElimination.chirtxt "Func @_CN7default14LambdaResource6<init>" | compare %f
// EXEC-PIPE-0: %run main
// EXEC: %compiler %cmp_opt %local -O2 -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt %local -O2 -g -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// ASSERT: scan-1 Constant(true)
// ASSERT: scan Lambda
// ASSERT: regex %(?P<trueVal>\d+): Bool @local! = Constant\(true\)\n\s*%\d+: Unit = StoreElementRef\(%(?P=trueVal), %0, 1\)\n\s*Exit\(

var lambdaRuns: Int64 = 0
var finalizers: Int64 = 0
var finalizedSum: Int64 = 0

class LambdaResource {
    public var id: Int64
    public init(this @local!, id: Int64, fail: Bool) {
        exclave {
            let getId = { =>
                lambdaRuns++
                id
            }
            this.id = getId()
            if (fail) { throw Exception("construction failed") }
        }
    }
    ~init(this @local!) {
        finalizers++
        finalizedSum += id
    }
}

func useResource(fail: Bool): Unit {
    let value = LambdaResource(7, fail)
    if (value.id != 7) { throw Exception("incorrect initialized value") }
}

main(): Int64 {
    try {
        useResource(true)
        return 1
    } catch (_: Exception) {}
    if (finalizers != 0 || lambdaRuns != 1) { return 2 }
    useResource(false)
    if (finalizers != 1 || finalizedSum != 7 || lambdaRuns != 2) { return 3 }
    return 0
}

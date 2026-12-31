// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// Every normal constructor exit inside an Exclave must mark the object initialized.
// Check after unreachable-block elimination: an unreachable outer Exit must not mask a missing store.
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %local -O0 %disableFuncInlining %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_UnreachableBlockElimination.chirtxt "Func @_CN7default13BlockResource6<init>" | compare %f
// EXEC-PIPE-0: %run main
// EXEC: %compiler %cmp_opt %local -O2 -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt %local -O2 -g -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// ASSERT: scan-2 Constant(true)
// ASSERT: regex %(?P<falseVal>\d+): Bool @local! = Constant\(false\)[\s\S]*?StoreElementRef\(%(?P=falseVal), %0, 1\)
// ASSERT: regex %(?P<trueVal>\d+): Bool @local! = Constant\(true\)\n\s*%\d+: Unit = StoreElementRef\(%(?P=trueVal), %0, 1\)\n\s*Exit\(

var functionFinalizers: Int64 = 0
var blockFinalizers: Int64 = 0
var finalizedSum: Int64 = 0

class FunctionResource {
    public var id: Int64
    public exclave init(this @local!, id: Int64) { this.id = id }
    ~init(this @local!) { functionFinalizers++ }
}

class BlockResource {
    public var id: Int64
    public init(this @local!, id: Int64) {
        exclave {
            this.id = id
            if (id == 2) { return }
            this.id += 10
        }
    }
    ~init(this @local!) {
        blockFinalizers++
        finalizedSum += id
    }
}

func useResources(): Unit {
    let a = FunctionResource(1)
    let b = BlockResource(2)
    let c = BlockResource(3)
    if (a.id != 1 || b.id != 2 || c.id != 13) {
        throw Exception("incorrect initialized values")
    }
}

main(): Int64 {
    useResources()
    if (functionFinalizers != 1 || blockFinalizers != 2 || finalizedSum != 15) {
        println("finalizers: function=${functionFinalizers}, block=${blockFinalizers}, sum=${finalizedSum}")
        return 1
    }
    return 0
}

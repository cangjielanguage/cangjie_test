// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableCompileDebug --dump-chir -Woff unused %f -o declaration_debug
// EXEC: %python pick_defination.py declaration_debug_CHIR/[0-9]*_AST_CHIR.chirtxt "Func @_CN7default14tryDeclarationHv(" | compare %f --assert_flag=ASSERT_DECL
// EXEC: %python pick_defination.py declaration_debug_CHIR/[0-9]*_AST_CHIR.chirtxt "Func @_CN7default18mutableDeclarationHv(" | compare %f --assert_flag=ASSERT_DECL
// EXEC: %python pick_defination.py declaration_debug_CHIR/[0-9]*_AST_CHIR.chirtxt "Func @_CN7default20immutableDeclarationHv(" | compare %f --assert_flag=ASSERT_DECL
// EXEC: %python pick_defination.py declaration_debug_CHIR/[0-9]*_AST_CHIR.chirtxt "Func @_CN7default18patternDeclarationHv(" | compare %f --assert_flag=ASSERT_DECL
// EXEC: %python pick_defination.py declaration_debug_CHIR/[0-9]*_AST_CHIR.chirtxt "Func @_CN7default19functionDeclarationHv(" | compare %f --assert_flag=ASSERT_DECL
// ASSERT_DECL: regex (?P<result>%[0-9]+)\[result\]: Unit& = Allocate\(Unit\)
// ASSERT_DECL: regex (?P<unit>%[0-9]+): Unit = Constant\(unit\)\n\s*%[0-9]+: Unit = Store\((?P=unit), (?P=result)\)
// ASSERT_DECL: scan-not : Unit = ClassStaticCast(
// EXEC: %python pick_defination.py declaration_debug_CHIR/[0-9]*_AST_CHIR.chirtxt "Func @_CN7default16expressionResultHv(" | compare %f --assert_flag=ASSERT_EXPR
// ASSERT_EXPR: scan : Int64 = Load(
// ASSERT_EXPR: scan : Int64 = Add(
// RUN-EXEC-PIPE-0: %run declaration_debug
// EXEC: %compiler %cmp_opt -Woff unused %f -o declaration_o0
// RUN-EXEC-PIPE-0: %run declaration_o0
// EXEC: %compiler %cmp_opt %enableO2 %enableCompileDebug -Woff unused %f -o declaration_o2
// RUN-EXEC-PIPE-0: %run declaration_o2

var effects: Int64 = 0

func bump(): Int64 {
    effects++
    return effects
}

func expectUnit(value: Unit): Unit {}

// Match the block used by cjdb to evaluate a variable declaration ending in a Unit-valued try.
func tryDeclaration(): Unit {
    var a = 1
    let result = unsafe {
        var value = try {
            a = a + 2
        } catch (e: ArithmeticException) {
            println("an arithmeticException happened: " + e.toString())
        }
    }
    if (a != 3) { throw Exception("try declaration lost its side effect") }
    return result
}

func mutableDeclaration(): Unit {
    let result = unsafe {
        var value = bump()
    }
    return result
}

func immutableDeclaration(): Unit {
    let result = unsafe {
        let value = bump()
    }
    return result
}

func patternDeclaration(): Unit {
    let result = unsafe {
        let (first, second) = (bump(), bump())
    }
    return result
}

func functionDeclaration(): Unit {
    let result = unsafe {
        func local(): Int64 { 1 }
    }
    return result
}

func expressionResult(): Int64 {
    unsafe {
        let value = bump()
        value + 10
    }
}

main() {
    expectUnit(tryDeclaration())
    expectUnit(mutableDeclaration())
    expectUnit(immutableDeclaration())
    expectUnit(patternDeclaration())
    expectUnit(functionDeclaration())
    if (expressionResult() != 15 || effects != 5) { return 1 }
    var sum: Int64 = 0
    for (i in 1..=3) { sum += i }
    if (sum != 6) { return 2 }
    return 0
}

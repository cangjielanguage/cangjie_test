// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.expect.out
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Round-trip guard for issue 1855 (runtime fix in PR 2221): annotation
// attribute text travels through flatbuffers without token-kind information
// and is re-materialized by createAnnotation (parse_node.cj) as IDENTIFIER
// or, for unsafe payloads, as an escaped STRING_LITERAL. parseDecl goes
// through the compiler parser and AST flatbuffer, so parsing a declaration
// with built-in @Attribute covers the observable render -> re-parse contract:
// valid identifier attributes stay identifiers, string attributes are emitted
// as safely escaped string literals, and hostile quotes in a string
// attribute must not inject a new declaration into the rendered source.

import std.ast.*

func checkSingleClass(rendered: String, why: String): Int64 {
    try {
        let program = parseProgram(cangjieLex(rendered))
        if (program.decls.size != 1) {
            println("ROUND-TRIP-BROKEN: ${why}, decl count ${program.decls.size}")
            println(rendered)
            return 1
        }
        match (program.decls[0]) {
            case c: ClassDecl =>
                if (c.identifier.value != "C") {
                    println("ROUND-TRIP-BROKEN: ${why}, renamed class")
                    println(rendered)
                    return 1
                }
            case _ =>
                println("ROUND-TRIP-BROKEN: ${why}, first decl is not ClassDecl")
                println(rendered)
                return 1
        }
    } catch (e: Exception) {
        println("ROUND-TRIP-BROKEN: ${why}, reparse failed: ${e}")
        println(rendered)
        return 1
    }
    return 0
}

main(): Int64 {
    // Case 1: identifier-like attribute keeps IDENTIFIER shape.
    let rendered1 = parseDecl(cangjieLex("@Attribute[attr]\nclass C {}")).toTokens().toString()
    if (!rendered1.contains("@Attribute[attr]")) {
        println("ROUND-TRIP-BROKEN: identifier attribute restructured")
        println(rendered1)
        return 1
    }
    if (checkSingleClass(rendered1, "identifier attribute") != 0) {
        return 1
    }

    // Case 2: string attribute "12" is escaped as a string literal rather than
    // emitted as an unquoted identifier.
    let rendered2 = parseDecl(cangjieLex("@Attribute[\"12\"]\nclass C {}")).toTokens().toString()
    if (!rendered2.contains("@Attribute[\"12\"]")) {
        println("ROUND-TRIP-BROKEN: string attribute was not preserved as string")
        println(rendered2)
        return 1
    }
    if (checkSingleClass(rendered2, "string attribute") != 0) {
        return 1
    }

    // Case 3: non-ASCII identifier attribute stays an identifier.
    let rendered3 = parseDecl(cangjieLex("@Attribute[仓颉]\nclass C {}")).toTokens().toString()
    if (!rendered3.contains("@Attribute[仓颉]")) {
        println("ROUND-TRIP-BROKEN: non-ASCII identifier attribute restructured")
        println(rendered3)
        return 1
    }
    if (checkSingleClass(rendered3, "non-ASCII attribute") != 0) {
        return 1
    }

    // Case 4: hostile quotes and declaration text inside a string attribute
    // must stay inside the escaped literal and render one ClassDecl only.
    let rendered4 = parseDecl(
        cangjieLex("@Attribute[\"a\\\"; let pwned = 1; let y = \\\"\"]\nclass C {}")
    ).toTokens().toString()
    if (!rendered4.contains("@Attribute[\"a\\\"; let pwned = 1; let y = \\\"\"]")) {
        println("ROUND-TRIP-BROKEN: hostile attribute not re-escaped")
        println(rendered4)
        return 1
    }
    if (checkSingleClass(rendered4, "hostile attribute") != 0) {
        return 1
    }

    println("SECURITY-OK")
    return 0
}

/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// EXEC: %compiler %cmp_opt_chir2hlir %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

internal import std.ast.*

main(): Int64 {
    // Parsing a class whose member carries the common modifier must not abort the
    // process when there is no file context (libast path), see AUDIT-184.
    let decl = parseDecl(cangjieLex("common class A { common func f(): Unit }"))
    let classDecl = match (decl as ClassDecl) {
        case Some(v) => v
        case None => return 1
    }
    if (classDecl.identifier.value != "A") {
        return 2
    }
    if (classDecl.body.decls.size != 1) {
        return 3
    }
    let funcDecl = match (classDecl.body.decls[0] as FuncDecl) {
        case Some(v) => v
        case None => return 4
    }
    if (funcDecl.identifier.value != "f") {
        return 5
    }
    // The member modifier must survive the libast round-trip.
    if (!funcDecl.toTokens().toString().contains("common func f")) {
        return 6
    }

    // specific is the other CJMP modifier that reaches the same check.
    let specificDecl = parseDecl(cangjieLex("specific class A { specific func f(): Unit }"))
    let specificClass = match (specificDecl as ClassDecl) {
        case Some(v) => v
        case None => return 7
    }
    if (specificClass.identifier.value != "A" || specificClass.body.decls.size != 1) {
        return 8
    }
    let specificFunc = match (specificClass.body.decls[0] as FuncDecl) {
        case Some(v) => v
        case None => return 9
    }
    if (specificFunc.identifier.value != "f") {
        return 10
    }
    if (!specificFunc.toTokens().toString().contains("specific func f")) {
        return 11
    }

    // parseDeclFragment is the other libast entry point covered by the fix.
    let (fragmentDecl, _) = parseDeclFragment(cangjieLex("common class A { common func f(): Unit }"))
    let fragmentClass = match (fragmentDecl as ClassDecl) {
        case Some(v) => v
        case None => return 12
    }
    if (fragmentClass.identifier.value != "A" || fragmentClass.body.decls.size != 1) {
        return 13
    }
    let fragmentFunc = match (fragmentClass.body.decls[0] as FuncDecl) {
        case Some(v) => v
        case None => return 14
    }
    if (fragmentFunc.identifier.value != "f") {
        return 15
    }
    if (!fragmentFunc.toTokens().toString().contains("common func f")) {
        return 16
    }
    return 0
}

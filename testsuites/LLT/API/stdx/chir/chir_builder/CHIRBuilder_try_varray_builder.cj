/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_args | compare %f

/* SCAN
builder and branches: true
initializer replacement: true
repeat initializer: true
round trip: true
invalid normal branch: true
invalid error branch: true
*/

import stdx.chir.*

func isNullValue(value: Value): Bool {
    if (let Some(local) <- (value as LocalVar)) {
        if (let Some(constant) <- (local.expr as Constant)) {
            return (constant.operands[0] as NullLiteral).isSome()
        }
    }
    return false
}

func rejectsInvalidBranch(expr: TryVArrayBuilder, replacement: Value, normal: Bool): Bool {
    let original = if (normal) { expr.normalBranch } else { expr.errorBranch }
    let name = if (normal) { "normal" } else { "error" }
    expr.replaceOperand(original, replacement)
    try {
        let branch = if (normal) { expr.normalBranch } else { expr.errorBranch }
        throw Exception("Invalid branch was accepted: ${branch.toString()}")
    } catch (e: CHIRException) {
        return e.message.contains("TryVArrayBuilder ${name} branch operand") && e.message.contains("is not a block")
    } finally {
        expr.replaceOperand(replacement, original)
    }
}

func verifyFunction(pkg: Package, name: String, byFunction: Bool): Bool {
    let entry = pkg.getSpecifiedFunction(name).getOrThrow().body.getOrThrow().entryBlock
    let expr = (entry.exprs[entry.exprs.size - 1] as TryVArrayBuilder).getOrThrow()
    let normal = expr.normalBranch
    let err = expr.errorBranch
    return expr.isTerminator() && expr.hasExceptionBranch() && expr.successors.size == 2 &&
        expr.successors[0] == normal && expr.successors[1] == err &&
        normal.predecessors.size == 1 && normal.predecessors[0] == entry &&
        err.predecessors.size == 1 && err.predecessors[0] == entry &&
        isNullValue(expr.initVal) == byFunction && isNullValue(expr.initFunc) != byFunction &&
        expr.result.ty == VArrayType.get(IntType.getInt32(), 2)
}

main() {
    let name = "pkg.try.varray"
    let pkg = Package(name, AccessLevel.Public)
    let i32 = IntType.getInt32()
    let i64 = IntType.getInt64()
    let ty = VArrayType.get(i32, 2)
    let initFn = pkg.addFunction(FuncType.get([i64], i32), "init", "init", name)
    let replacement = pkg.addFunction(FuncType.get([i64], i32), "replacement", "replacement", name)

    let fn = pkg.addFunction(FuncType.get([], UnitType.get()), "byFunction", "byFunction", name)
    fn.initBody()
    let body = fn.body.getOrThrow()
    let entry = body.entryBlock
    let normal = body.appendBlock()
    let err = body.appendBlock()
    normal.appendExpr(Exit.create())
    err.appendExpr(Exit.create())
    let builder = CHIRBuilder(entry)
    let size = builder.createConstant(IntLiteral.get(i64, 2u64)).result
    let value = builder.createConstant(IntLiteral.get(i32, 7u64)).result
    let nullValue = builder.createConstant(NullLiteral.get(i32)).result
    let nullFunc = builder.createConstant(NullLiteral.get(initFn.funcType)).result
    // The unused initializer is a Constant(null), as in compiler-emitted CHIR.
    builder.createVArrayBuilder(ty, size, value, nullFunc)
    let byFunction = builder.createVArrayBuilder(ty, size, nullValue, initFn)
    let expr = builder.createTryVArrayBuilder(ty, size, nullValue, initFn, normal, err)
    println("builder and branches: ${verifyFunction(pkg, "byFunction", true) && expr.size == size}")

    expr.replaceOperand(initFn, replacement)
    let replaced = expr.initFunc == replacement &&
        replacement.users.size == 1 && replacement.users[0] == expr &&
        initFn.users.size == 1 && initFn.users[0] == byFunction
    println("initializer replacement: ${replaced}")

    let repeatFn = pkg.addFunction(FuncType.get([], UnitType.get()), "byValue", "byValue", name)
    repeatFn.initBody()
    let repeatBody = repeatFn.body.getOrThrow()
    let repeatEntry = repeatBody.entryBlock
    let repeatNormal = repeatBody.appendBlock()
    let repeatErr = repeatBody.appendBlock()
    repeatNormal.appendExpr(Exit.create())
    repeatErr.appendExpr(Exit.create())
    let repeatBuilder = CHIRBuilder(repeatEntry)
    let repeatSize = repeatBuilder.createConstant(IntLiteral.get(i64, 2u64)).result
    let repeatValue = repeatBuilder.createConstant(IntLiteral.get(i32, 9u64)).result
    let repeatNullFunc = repeatBuilder.createConstant(NullLiteral.get(initFn.funcType)).result
    let repeatExpr = TryVArrayBuilder.create(ty, repeatSize, repeatValue, repeatNullFunc, repeatNormal, repeatErr)
    repeatEntry.appendExpr(repeatExpr)
    let repeatOk = verifyFunction(pkg, "byValue", false) && repeatExpr.initVal == repeatValue
    println("repeat initializer: ${repeatOk}")

    let before = pkg.toString()
    let (data, length) = serializePackage(pkg)
    let restored = deserializePackage(data, length)
    unsafe { freeSerializedMemory() }
    let restoredFn = restored.getSpecifiedFunction("byFunction").getOrThrow()
    let restoredEntry = restoredFn.body.getOrThrow().entryBlock
    let ordinary = restoredEntry.exprs.filter({ e => (e as VArrayBuilder).isSome() })
    let restoredRepeat = (ordinary[0] as VArrayBuilder).getOrThrow()
    let restoredFunction = (ordinary[1] as VArrayBuilder).getOrThrow()
    let restoredTry = (restoredEntry.exprs[restoredEntry.exprs.size - 1] as TryVArrayBuilder).getOrThrow()
    let initializersOk = !isNullValue(restoredRepeat.initVal) && isNullValue(restoredRepeat.initFunc) &&
        isNullValue(restoredFunction.initVal) && !isNullValue(restoredFunction.initFunc) &&
        restoredTry.initFunc == restored.getSpecifiedFunction("replacement").getOrThrow()
    let roundTripOk = before == restored.toString() && initializersOk &&
        verifyFunction(restored, "byFunction", true) && verifyFunction(restored, "byValue", false)
    println("round trip: ${roundTripOk}")
    println("invalid normal branch: ${rejectsInvalidBranch(expr, value, true)}")
    println("invalid error branch: ${rejectsInvalidBranch(expr, value, false)}")
}

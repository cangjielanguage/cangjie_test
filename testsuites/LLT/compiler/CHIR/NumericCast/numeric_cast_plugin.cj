// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package numeric_cast_plugin

import stdx.chir.*
import stdx.plugin.*

// Replace marked stubs so LLTs exercise internal casts without extending source-language conversions.
@CHIRPlugin
class NumericLikeCasts {
    public override func run(pkg: Package): Bool {
        for (f in pkg.functions) {
            if (f.body.isNone() || f.isImported()) {
                continue
            }
            let name = f.srcCodeName
            if (name.startsWith("try_") || name.startsWith("bad_try_")) {
                rewriteTry(f)
            } else if (name.startsWith("cast_") || name.startsWith("wrap_") ||
                name.startsWith("sat_") || name.startsWith("static_nothing_") || name.startsWith("bad_")) {
                rewriteCast(f)
            }
        }
        return true
    }

    private func rewriteCast(f: Function): Unit {
        let ret = f.returnValue.getOrThrow()
        for (block in f.body.getOrThrow().blocks) {
            for (expr in block.exprs) {
                if (let Some(store) <- (expr as Store) && store.dstAddress == ret) {
                    let builder = CHIRBuilder(InsertPosition.Before(store))
                    var source: Value = f.parameters[0]
                    if (f.srcCodeName.contains("_nan_")) {
                        source = builder.createConstant(FloatLiteral.get(FloatType.getFloat64(), Float64.NaN)).result
                    } else if (f.srcCodeName.contains("_posinf_")) {
                        source = builder.createConstant(FloatLiteral.get(FloatType.getFloat64(), Float64.Inf)).result
                    } else if (f.srcCodeName.contains("_neginf_")) {
                        source = builder.createConstant(FloatLiteral.get(FloatType.getFloat64(), -Float64.Inf)).result
                    } else if (f.srcCodeName.startsWith("bad_ref_")) {
                        source = builder.createAllocate(IntType.getInt32()).result
                    }
                    let target: Type = if (f.srcCodeName.contains("_nothing_target_")) {
                        NothingType.get()
                    } else {
                        f.funcType.returnType
                    }
                    if (f.srcCodeName.startsWith("bad_static_") || f.srcCodeName.startsWith("bad_modal_") ||
                        f.srcCodeName.startsWith("static_nothing_")) {
                        let cast = builder.createStaticCast(source, target)
                        store.replaceOperand(store.srcValue, cast.result)
                    } else {
                        let overflow = if (f.srcCodeName.startsWith("wrap_")) {
                            OverflowStrategy.Wrapping
                        } else if (f.srcCodeName.startsWith("sat_")) {
                            OverflowStrategy.Saturating
                        } else {
                            OverflowStrategy.Throwing
                        }
                        let cast = builder.createNumericCast(source, target, overflow)
                        store.replaceOperand(store.srcValue, cast.result)
                    }
                }
            }
        }
    }

    private func rewriteTry(f: Function): Unit {
        var rewritten = false
        for (block in f.body.getOrThrow().blocks) {
            for (expr in block.exprs) {
                if (expr.hasExceptionBranch()) {
                    let successors = expr.successors
                    if (successors.size != 2) {
                        throw Exception("Expected normal and error successors in '${f.srcCodeName}'")
                    }
                    // CHIR exception terminators list the normal successor before the error successor.
                    let normal = successors[0]
                    let error = successors[1]
                    let source: Value = if (f.srcCodeName.contains("_nan_")) {
                        CHIRBuilder(InsertPosition.Before(expr)).createConstant(
                            FloatLiteral.get(FloatType.getFloat64(), Float64.NaN)).result
                    } else {
                        f.parameters[0]
                    }
                    let target: Type = if (f.srcCodeName.contains("_nothing_target_")) {
                        NothingType.get()
                    } else {
                        f.funcType.returnType
                    }
                    let cast = TryNumericCast.create(source, target, normal, error)
                    expr.result.replaceWith(cast.result)
                    expr.destroySelf()
                    block.appendExpr(cast)
                    for (normalExpr in normal.exprs) {
                        if (let Some(store) <- (normalExpr as Store) &&
                            store.dstAddress == f.returnValue.getOrThrow()) {
                            store.replaceOperand(store.srcValue, cast.result)
                        }
                    }
                    rewritten = true
                }
            }
        }
        if (!rewritten) {
            throw Exception("No exception terminator found in '${f.srcCodeName}'")
        }
    }
}

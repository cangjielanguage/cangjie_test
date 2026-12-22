// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package exception_unwind_plugin

import std.collection.*
import stdx.chir.*
import stdx.plugin.*

// Exception constructors are not const in source. Supply an initialized payload
// directly in CHIR, then evaluate the source-written throw/catch control flow.
// This tests interpreter infrastructure without changing source const semantics.
@CHIRPlugin
class ExceptionUnwindInput {
    public override func run(pkg: Package): Bool {
        var constructors = 0
        var wrappers = 0
        for (f in pkg.functions) {
            if (f.isClassConstructor() && let Some(parent) <- f.declaredParent &&
                (parent.srcCodeName == "ProbeException" || parent.srcCodeName == "Exception" ||
                    parent.srcCodeName == "Object")) {
                // Include exception class metadata for the typed catch tests.
                f.setConst(true)
            }
            if (f.isImported() || f.body.isNone()) { continue }
            if (f.srcCodeName.startsWith("injected") || f.srcCodeName == "makeProbe") {
                f.setConst(true)
                f.setNoInline(true)
            }
            if (f.srcCodeName == "makeProbe") {
                constructors += initializePayload(f)
            }
            if (f.srcCodeName.startsWith("evaluate")) {
                let name = f.srcCodeName.replace("evaluate", "injected")
                let target = pkg.functions.filter({ candidate => candidate.srcCodeName == name })
                if (target.size != 1) { throw Exception("Missing exception fixture '${name}'") }
                wrappers += replaceResult(f, target[0])
            }
        }
        return constructors == 1 && wrappers == 5
    }

    private func initializePayload(f: Function): Int64 {
        var changed = 0
        for (block in f.body.getOrThrow().blocks) {
            for (expr in block.exprs) {
                if (let Some(call) <- (expr as Apply) &&
                    let Some(ctor) <- (call.callee as Function) && ctor.isClassConstructor() &&
                    let Some(parent) <- ctor.declaredParent && parent.srcCodeName == "ProbeException") {
                    let args = call.getArgs()
                    let builder = CHIRBuilder(InsertPosition.Before(call))
                    // The inherited Exception fields are never read by the fixture.
                    builder.createStoreElementByName(args[1], args[0], ArrayList<String>(["payload"]))
                    let unit = builder.createConstant(UnitLiteral.get()).result
                    call.result.replaceWith(unit)
                    call.destroySelf()
                    changed++
                }
            }
        }
        return changed
    }

    private func replaceResult(f: Function, target: Function): Int64 {
        var changed = 0
        for (block in f.body.getOrThrow().blocks) {
            for (expr in block.exprs) {
                if (let Some(store) <- (expr as Store) && store.dstAddress == f.returnValue.getOrThrow()) {
                    let builder = CHIRBuilder(InsertPosition.Before(store))
                    let call = builder.createApply(target, FuncCallContext([f.parameters[0]], [], None))
                    store.replaceOperand(store.srcValue, call.result)
                    changed++
                }
            }
        }
        return changed
    }
}

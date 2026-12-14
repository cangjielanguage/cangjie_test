// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// Supply an existing TryApply before canonicalization: source-level generic
// interface calls normally use TryInvoke. S inherits I.twice without overriding
// it, so the plugin's direct call to that default implementation is equivalent.

// SEPARATE-FILE: plugin.cj
// (Linux) EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager plugin.cj --output-type=dylib -o libmut_receiver.%dylib_suffix
package mut_receiver_plugin

import stdx.chir.*
import stdx.plugin.*

class DirectCallVisitor <: CHIRVisitor {
    public var count: Int64 = 0

    public override func action(expr: Expression): IRActionMode {
        if (let Some(call) <- (expr as TryInvoke) && call.callee.srcCodeName == "twice") {
            let args = call.getArgs()
            let context = FuncCallContext(args, call.instantiatedTypeArgs, Some(args[0].ty))
            let replacement = TryApply.create(call.callee, context, call.normalBranch, call.errorBranch)
            let owner = call.owner
            call.result.replaceWith(replacement.result)
            call.destroySelf()
            owner.appendExpr(replacement)
            count++
        }
        return IRActionMode.Continue
    }
}

@CHIRPlugin
class DirectCallPlugin {
    public override func run(pkg: Package): Bool {
        let visitor = DirectCallVisitor()
        for (fn in pkg.functions) {
            if (!fn.isImported() && fn.srcCodeName == "runApplied") {
                visitor.walk(fn)
            }
        }
        return visitor.count == 1
    }
}

// SEPARATE-FILE: input.check
// ASSERT: scan-1 TryApply(
// ASSERT: scan-not TryInvoke(
// ASSERT: scan-not StoreElementRef(

// SEPARATE-FILE: cleanup.check
// ASSERT: scan-1 TryApply(
// ASSERT: scan-2 StoreElementRef(
// ASSERT: scan-2 CastToGeneric(
// ASSERT: scan RaiseException(
// ASSERT: scan-not = Apply(
// ASSERT: scan-not TryInvoke(
// ASSERT: regex-begin %(?P<result>\d+): Int64 = TryApply\(
// ASSERT: regex-after TryAdd\(%(?P=result),

// SEPARATE-FILE: runtime.check
// ASSERT: scan-full normal=102 thrown=-7 final=106 value=6\n

// SEPARATE-FILE: main.cj
// (Linux) EXEC: %set_stdx_path %compiler %cmp_opt -O0 main.cj --plugin=./libmut_receiver.%dylib_suffix --dump-chir -o %output
// (Linux) EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_PLUGIN.chirtxt "Func @_CN7default6HolderIG_E10runAppliedHb" | compare input.check
// (Linux) EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_Canonicalization.chirtxt "Func @_CN7default6HolderIG_E10runAppliedHb" | compare cleanup.check
// (Linux) EXEC: %run %output | compare runtime.check
// (Linux) EXEC: %set_stdx_path %compiler %cmp_opt -O2 main.cj --plugin=./libmut_receiver.%dylib_suffix --dump-chir -o %output
// (Linux) EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_PLUGIN.chirtxt "Func @_CN7default6HolderIG_E10runAppliedHb" | compare input.check
// (Linux) EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_Canonicalization.chirtxt "Func @_CN7default6HolderIG_E10runAppliedHb" | compare cleanup.check
// (Linux) EXEC: %run %output | compare runtime.check

class MutationException <: Exception {}

interface I {
    mut func bump(fail: Bool): Int64
    mut func twice(fail: Bool): Int64 {
        bump(false)
        bump(fail)
    }
}

struct S <: I {
    var n: Int64 = 0
    public mut func bump(fail: Bool): Int64 {
        n++
        if (fail) { throw MutationException() }
        n
    }
}

class Holder<T> where T <: I {
    var value: T
    init(value: T) { this.value = value }
    public func runApplied(fail: Bool): Int64 {
        try { value.twice(fail) + 100 } catch (_: MutationException) { -7 }
    }
}

main(): Int64 {
    let holder = Holder(S())
    let normal = holder.runApplied(false)
    if (normal != 102 || holder.value.n != 2) { return 1 }
    let thrown = holder.runApplied(true)
    if (thrown != -7 || holder.value.n != 4) { return 2 }
    let finalResult = holder.runApplied(false)
    if (finalResult != 106 || holder.value.n != 6) { return 3 }
    println("normal=${normal} thrown=${thrown} final=${finalResult} value=${holder.value.n}")
    return 0
}

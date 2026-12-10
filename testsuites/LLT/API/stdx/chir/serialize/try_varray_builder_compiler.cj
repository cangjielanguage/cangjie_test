/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: sourceFile/try_varray_builder_source.cj
// EXEC: %compiler %cmp_opt -O0 --emit-chir=raw --output-type=staticlib try_varray_builder_source.cj -o varray_source.chir
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_args | compare %f

/* SCAN
compiler TryVArrayBuilder: true
compiler round trip: true
*/

import std.fs.*
import stdx.chir.*

func isNullValue(value: Value): Bool {
    if (let Some(local) <- (value as LocalVar)) {
        if (let Some(constant) <- (local.expr as Constant)) {
            return (constant.operands[0] as NullLiteral).isSome()
        }
    }
    return false
}

class TryBuilderVisitor <: CHIRVisitor {
    public var count: Int64 = 0
    public var valid: Bool = true
    public var nodes: String = ""

    public override func action(expr: Expression): IRActionMode {
        if (let Some(builder) <- (expr as TryVArrayBuilder)) {
            count++
            nodes += builder.toString() + "\n"
            valid = valid && builder.isTerminator() && builder.hasExceptionBranch() &&
                isNullValue(builder.initVal) && !isNullValue(builder.initFunc) && builder.successors.size == 2 &&
                builder.successors[0] == builder.normalBranch && builder.successors[1] == builder.errorBranch &&
                builder.result.ty.stripAllRefs().isVArrayType()
        }
        return IRActionMode.Continue
    }
}

func inspect(pkg: Package): TryBuilderVisitor {
    let visitor = TryBuilderVisitor()
    for (fn in pkg.functions) {
        visitor.walk(fn)
    }
    return visitor
}

main() {
    let bytes = File.readFrom("varray_source.chir")
    let pkg = unsafe {
        let raw = acquireArrayRawData(bytes)
        let result = deserializePackage(CPointer<UInt8>(raw.pointer), bytes.size)
        releaseArrayRawData(raw)
        result
    }
    let before = inspect(pkg)
    println("compiler TryVArrayBuilder: ${before.count > 0 && before.valid}")
    let (data, length) = serializePackage(pkg)
    let restored = deserializePackage(data, length)
    unsafe { freeSerializedMemory() }
    let after = inspect(restored)
    // Imported declarations may be emitted in another order; compare the target nodes,
    // including their result, operands, successors, attributes and source location.
    let roundTripOk = before.count > 0 && after.count == before.count && after.valid && before.nodes == after.nodes
    println("compiler round trip: ${roundTripOk}")
}

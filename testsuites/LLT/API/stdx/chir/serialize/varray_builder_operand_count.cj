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
VArrayBuilder invalid counts: true
TryVArrayBuilder invalid counts: true
TryVArrayBuilder invalid branches: true
*/

import stdx.chir.*

// Read FlatBuffers offsets from a buffer produced by serializePackage. Alter
// only the operand vector length; all tables and value IDs remain intact.
func readLE(data: CPointer<UInt8>, offset: Int64, width: Int64): Int64 {
    var value = 0
    for (i in 0..width) {
        value = value | (Int64(unsafe { data.read(offset + i) }) << (8 * i))
    }
    return value
}

func field(data: CPointer<UInt8>, table: Int64, slot: Int64): Int64 {
    let raw = readLE(data, table, 4)
    let displacement = if (raw > 0x7FFFFFFF) { raw - 0x100000000 } else { raw }
    let vtable = table - displacement
    let offset = readLE(data, vtable + 4 + slot * 2, 2)
    return table + offset
}

func operandVector(data: CPointer<UInt8>, expected: Int64): Int64 {
    let root = readLE(data, 0, 4)
    // CHIRPackage: exprs_type is slot 7 and exprs is slot 8 in StdxChirFormat.fbs.
    let tagsField = field(data, root, 7)
    let tags = tagsField + readLE(data, tagsField, 4)
    let exprsField = field(data, root, 8)
    let exprs = exprsField + readLE(data, exprsField, 4)
    for (i in 0..readLE(data, exprs, 4)) {
        // ExpressionElem.Expression is union tag 1. This fixture has exactly
        // one generic Expression with three (ordinary) or five (try) operands.
        if (readLE(data, tags + 4 + i, 1) != 1) { continue }
        let element = exprs + 4 + i * 4
        let expr = element + readLE(data, element, 4)
        let operandsField = field(data, expr, 2)
        if (operandsField == expr) { continue }
        let operands = operandsField + readLE(data, operandsField, 4)
        if (readLE(data, operands, 4) == expected) { return operands }
    }
    throw Exception("VArrayBuilder operand vector not found")
}

func writeLE(data: CPointer<UInt8>, offset: Int64, value: Int64): Unit {
    for (i in 0..4) {
        unsafe { data.write(offset + i, UInt8((value >> (8 * i)) & 0xFF)) }
    }
}

func rejectInvalidBranches(data: CPointer<UInt8>, length: Int64, operands: Int64): Bool {
    // Reuse a valid non-Block value ID; do not alter buffer lengths or table offsets.
    let sizeId = readLE(data, operands + 4, 4)
    for (index in [3, 4]) {
        let offset = operands + 4 + index * 4
        let original = readLE(data, offset, 4)
        writeLE(data, offset, sizeId)
        var rejected = false
        try {
            deserializePackage(data, length)
        } catch (e: CHIRException) {
            rejected = e.message.contains("TryVArrayBuilder") && e.message.contains("branch operand")
        } finally {
            writeLE(data, offset, original)
        }
        if (!rejected) { return false }
    }
    return true
}

func check(tryBuilder: Bool, invalidBranches: Bool): Bool {
    let pkg = Package("operand.count", AccessLevel.Public)
    let fn = pkg.addFunction(FuncType.get([], UnitType.get()), "test", "test", pkg.name)
    fn.initBody()
    let body = fn.body.getOrThrow()
    let builder = CHIRBuilder(body.entryBlock)
    let i64 = IntType.getInt64()
    let size = builder.createConstant(IntLiteral.get(i64, 2u64)).result
    let value = builder.createConstant(IntLiteral.get(i64, 7u64)).result
    let unused = builder.createConstant(NullLiteral.get(FuncType.get([i64], i64))).result
    if (tryBuilder) {
        let normal = body.appendBlock()
        let err = body.appendBlock()
        normal.appendExpr(Exit.create())
        err.appendExpr(Exit.create())
        builder.createTryVArrayBuilder(VArrayType.get(i64, 2), size, value, unused, normal, err)
    } else {
        builder.createVArrayBuilder(VArrayType.get(i64, 2), size, value, unused)
        body.entryBlock.appendExpr(Exit.create())
    }
    let expected: Int64 = if (tryBuilder) { 5 } else { 3 }
    let kind = if (tryBuilder) { "TryVArrayBuilder" } else { "VArrayBuilder" }
    let (data, length) = serializePackage(pkg)
    try {
        let operands = operandVector(data, expected)
        if (invalidBranches) {
            return rejectInvalidBranches(data, length, operands)
        }
        for (count in 0..expected) {
            unsafe { data.write(operands, UInt8(count)) }
            var rejected = false
            try {
                deserializePackage(data, length)
            } catch (e: CHIRException) {
                rejected = e.message == "Invalid ${kind} operand count: ${count}, expected ${expected}."
            }
            if (!rejected) { return false }
        }
        // Restoring the valid count must still allow a complete round trip.
        unsafe { data.write(operands, UInt8(expected)) }
        return deserializePackage(data, length).toString() == pkg.toString()
    } finally {
        unsafe { freeSerializedMemory() }
    }
}

main() {
    println("VArrayBuilder invalid counts: ${check(false, false)}")
    println("TryVArrayBuilder invalid counts: ${check(true, false)}")
    println("TryVArrayBuilder invalid branches: ${check(true, true)}")
}

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package raw_array_layout_guard_plugin

import stdx.chir.*
import stdx.plugin.*

// A negative compiler-input test: keep the CHIR operand types valid, but make
// the allocation smaller than the following two-element literal initializer.
// This deliberately inconsistent input must fail before writing the elements.
@CHIRPlugin
class UndersizedLiteralAllocation {
    public override func run(pkg: Package): Bool {
        for (f in pkg.functions) {
            if (f.isImported() || f.body.isNone() || f.srcCodeName != "literalForGuard") {
                continue
            }
            var changed = 0
            for (block in f.body.getOrThrow().blocks) {
                for (expr in block.exprs) {
                    if (let Some(allocate) <- (expr as TryRawArrayAllocate)) {
                        let builder = CHIRBuilder(InsertPosition.Before(allocate))
                        let smallerSize = builder.createConstant(IntLiteral.get(IntType.getInt64(), 1u64)).result
                        // RawArrayAllocate's first normal operand is its element count.
                        allocate.replaceOperand(allocate.operands[0], smallerSize)
                        changed++
                    }
                }
            }
            if (changed != 1) {
                throw Exception("Expected exactly one raw-array allocation in literalForGuard")
            }
        }
        return true
    }
}

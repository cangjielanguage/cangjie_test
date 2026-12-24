// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package signed_multibranch_plugin

import stdx.chir.*
import stdx.plugin.*

// Source lowering normalizes selectors to UInt64. Restore a signed selector
// while preserving the case bit patterns and the original diagnostic metadata.
@CHIRPlugin
class SignedMultiBranch {
    public override func run(pkg: Package): Bool {
        for (f in pkg.functions) {
            if (f.body.isNone() || f.isImported() || !f.srcCodeName.startsWith("signed_")) {
                continue
            }
            for (block in f.body.getOrThrow().blocks) {
                for (expr in block.exprs) {
                    if (let Some(multi) <- (expr as MultiBranch)) {
                        var source = multi.condition
                        if (let Some(local) <- (source as LocalVar)) {
                            if (let Some(cast) <- (local.expr as NumericCast)) {
                                source = cast.srcValue
                            }
                        }
                        let target = if (source.ty == IntType.getUInt8()) {
                            IntType.getInt8()
                        } else if (source.ty == IntType.getUInt16()) {
                            IntType.getInt16()
                        } else if (source.ty == IntType.getUInt32()) {
                            IntType.getInt32()
                        } else if (source.ty == IntType.getUInt64()) {
                            IntType.getInt64()
                        } else {
                            throw Exception("Unexpected MultiBranch selector type")
                        }
                        let builder = CHIRBuilder(InsertPosition.Before(multi))
                        let signed = builder.createNumericCast(source, target, OverflowStrategy.Wrapping)
                        multi.replaceOperand(multi.condition, signed.result)
                    }
                }
            }
        }
        return true
    }
}

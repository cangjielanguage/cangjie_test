// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// SEPARATE-FILE: plugin.cj
// (Linux) EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager plugin.cj --output-type=dylib -o libvarray_plugin.%dylib_suffix
package varray_plugin

import stdx.chir.*
import stdx.plugin.*

class VArrayVisitor <: CHIRVisitor {
    public var count: Int64 = 0

    public override func action(expr: Expression): IRActionMode {
        if (let Some(builder) <- (expr as TryVArrayBuilder)) {
            if (!builder.isTerminator() || !builder.hasExceptionBranch() || builder.successors.size != 2 ||
                builder.successors[0] != builder.normalBranch || builder.successors[1] != builder.errorBranch ||
                !builder.result.ty.stripAllRefs().isVArrayType()) {
                throw Exception("Invalid compiler TryVArrayBuilder")
            }
            // Return a node constructed by stdx so the compiler must also read
            // its result, all three initializer operands and both successors.
            let replacement = TryVArrayBuilder.create(builder.result.ty, builder.size, builder.initVal,
                builder.initFunc, builder.normalBranch, builder.errorBranch)
            let owner = builder.owner
            builder.result.replaceWith(replacement.result)
            builder.destroySelf()
            owner.appendExpr(replacement)
            count++
        }
        return IRActionMode.Continue
    }
}

@CHIRPlugin
class VArrayPlugin {
    public override func run(pkg: Package): Bool {
        let visitor = VArrayVisitor()
        for (fn in pkg.functions) {
            if (!fn.isImported()) {
                visitor.walk(fn)
            }
        }
        // Reject a fixture that stopped exercising the serialized try node.
        return visitor.count >= 2
    }
}

// SEPARATE-FILE: main.cj
// (Linux) EXEC: %set_stdx_path %compiler %cmp_opt -O0 main.cj --plugin=./libvarray_plugin.%dylib_suffix -o %output
// (Linux) EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
12,42,7
*/
// (Linux) EXEC: %set_stdx_path %compiler %cmp_opt -O2 main.cj --plugin=./libvarray_plugin.%dylib_suffix -o %output
// (Linux) EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
12,42,7
*/
// (Linux) EXEC: %set_stdx_path %compiler %cmp_opt -O2 -g main.cj --plugin=./libvarray_plugin.%dylib_suffix -o %output
// (Linux) EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
12,42,7
*/

func sum(base: Int64): Int64 {
    try {
        let values = VArray<Int64, $3>({ i => base + i })
        values[0] + values[2]
    } catch (_: Exception) {
        -1
    }
}

func caught(): Int64 {
    try {
        let values = VArray<Int64, $3>({ i =>
            if (i == 1) {
                throw Exception("initializer failed")
            }
            i
        })
        values[2]
    } catch (_: Exception) {
        42
    }
}

func ordinary(base: Int64): Int64 {
    let values = VArray<Int64, $3>({ i => base + i })
    values[2]
}

main() {
    println("${sum(5)},${caught()},${ordinary(5)}")
}

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// SEPARATE-FILE: c/common.cj
// EXEC: %compiler %cmp_opt -Woff unused --experimental c/common.cj --output-type=chir --output-dir ./c
package initcheck

public interface Stopper {
    func fail(): Nothing
}

public class Thrower <: Stopper {
    public func fail(): Nothing { throw Exception("call") }
}

common class C {
    init(stopper: Stopper) {
        try {
            stopper.fail()
        } catch (e: Exception) {

        }
    }
}

// SEPARATE-FILE: p/platform.cj
// EXEC-1: %compiler %cmp_opt %diag_json %dumpCHIRDebug -Woff unused --experimental p/platform.cj --common-part-chir=c/initcheck.chir --common-part-cjo=c/initcheck.cjo --output-dir ./p > diagnostics.log 2>&1
// EXEC: %python pick_defination.py "p/initcheck_CHIR/[0-9]*_NothingTypeExprElimination.chirtxt" "Func @_CN9initcheck1C6<init>HC" > constructor.chirtxt
// EXEC-PIPE-0: %cat diagnostics.log constructor.chirtxt | compare %f
// ASSERT: scan-1 "Severity": "error"
// ASSERT: scan-1 "DiagKind": "chir_class_uninitialized_field"
// ASSERT: scan Nothing = TryInvoke(
// ASSERT: scan Exit() // skip: vic

// The platform member is introduced after the common constructor passed Sema.
// This makes the missing initialization a CHIR diagnostic.
package initcheck

specific class C {
    var value: Int64
    init(value_: Int64) {
        value = value_
    }
}

main(): Int64 {
    let _ = C(1)
    return 0
}

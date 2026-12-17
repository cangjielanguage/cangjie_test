// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: %n.lib.cj
// EXEC: %frontendCompiler %n.lib.cj --output-type=staticlib
// EXEC: %frontendCompiler %f --import-path . --output-type=staticlib --dump-chir
// EXEC: %cat consumer_CHIR/0_AST_CHIR.chirtxt | compare %f

package consumer

import pruning.*

public func consume(): KeptClass { keptFunction() }

public func readMembers(): Int64 {
    let obj = consume()
    return obj.keptMethod() + KeptClass.keptStatic() + KeptClass.keptCount + obj.keptProp
}

// ASSERT: scan srcCodeIdentifier: keptFunction
// ASSERT: scan srcCodeIdentifier: KeptClass
// ASSERT: scan srcCodeIdentifier: keptVirtual
// ASSERT: regex func @.*keptVirtual
// ASSERT: scan srcCodeIdentifier: keptMethod,
// ASSERT: scan srcCodeIdentifier: keptStatic,
// ASSERT: scan srcCodeIdentifier: keptCount,
// ASSERT: regex srcCodeIdentifier: .*keptPropget,.*kind: getter
// ASSERT: regex-not unusedMethod

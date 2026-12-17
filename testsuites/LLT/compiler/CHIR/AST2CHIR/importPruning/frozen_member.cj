// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: unused_imports.lib.cj
// EXEC: %frontendCompiler %enableO2 unused_imports.lib.cj --output-type=staticlib
// EXEC: %frontendCompiler %enableO2 %f --import-path . --output-type=staticlib --dump-chir
// EXEC: %cat consumer_CHIR/0_AST_CHIR.chirtxt | compare %f

package consumer

import pruning.*

public func readBox(): Int64 { FrozenBox<Int64>().frozenValue(7, true) }

// ASSERT: regex srcCodeIdentifier: FrozenBox, genericDecl: @.*FrozenBox
// ASSERT: regex srcCodeIdentifier: frozenValue,.*genericDecl: @.*FrozenBox.*frozenValue

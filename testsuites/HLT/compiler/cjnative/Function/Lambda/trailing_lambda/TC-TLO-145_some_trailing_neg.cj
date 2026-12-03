/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan trailing lambda cannot be used for non function nor option of function type

// TC-TLO-145: Some { } trailing negative
// Intent: Pin Some as not an applicable named entity — Some { λ } trailing rejected; its paren form Some({ λ }) as a normal argument stays legal. Accepted fails the case.
// Steps:
//   1. Trigger: main directly Some { x: Int64 => x }.
//   2. Assert: scan "trailing lambda cannot be used for non function nor option of function type".

main() {
    Some { x: Int64 => x }
}

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %enableEH %cmp_opt %f -o %output %diag_json
// ASSERT: scan sema_resume_no_with
// ASSERT: scan-not sema_invalid_node_after_check

import stdx.effect.Command

class Eff <: Command<Nothing> {}

main(): Unit {
    try {
        perform Eff()
    } handle (_: Eff) {
        resume
    }
}

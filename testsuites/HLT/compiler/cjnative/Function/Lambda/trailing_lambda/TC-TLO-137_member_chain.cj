/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 3 true

// TC-TLO-137: ArkUI-style member chain double callback
// Intent: Pin the chain shape — member-chain calls mounting Option-param callbacks with trailing usable; each link runs the callback and returns this to continue the chain. Chain broken or callback skipped fails the case.
// Steps:
//   1. Declare: Widget.onClick(cb: ?(Int64)->Unit) unwraps h(3) writing color, onFocus(cb: ?()->Unit) sets focused, both return this.
//   2. Trigger: w.onClick { x => w.color = x }.onFocus { => w.focused = true } — chained double mount.
//   3. Assert: scan "3 true" — both callbacks ran through unwrapping.

class Widget {
    var color: Int64 = 0
    var focused: Bool = false
    func onClick(cb: ?(Int64) -> Unit): Widget {
        if (let Some(h) <- cb) { h(3) }
        this
    }
    func onFocus(cb: ?() -> Unit): Widget {
        if (let Some(h) <- cb) { focused = true }
        this
    }
}
main() {
    let w = Widget()
    let chained = w
        .onClick { x => w.color = x }
        .onFocus { => w.focused = true }
    println("${chained.color} ${chained.focused}")
}

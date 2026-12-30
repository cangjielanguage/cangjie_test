/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

main() {
    a
        .f()
        .g(1) {
            x => x
        }
    a
        .f()
        .g( /* c */ 1) {
            x => x
        }
    a
        .f()
        .g( /* c */ b
                .h()
                .i()) /* d */ {
            x => x
        }
    a
        .f()
        .g?( /* c */ 1) {
            x => x
        }
    a
        .f()
        .g?(1) {
            x => x
        }
    a.f().g?[1]
    a
        .f()
        .g( /* c */ 1) // tail
    next()
    outer(
        a
            .f()
            .g( /* c */ 1) /* d */ {
                x => x
            },
        followingStep())
    outer(
        a
            .f()
            .g? /* a */ (1) {
                x => x
            },
        followingStep())
    outer(
        a
            .first()
            .last?( /* c */ x,
                y) {
                z => z
            },
        next())
    outer(
        a
            .last(
                x) /* d */ {
                z => z
            },
        next())
    outer(f?(1) {
            x => x
        }, next())
    outer(a
            .f()
            .g(1) {
                x => x
            }, next())
}

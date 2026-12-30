/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

main() {
    try {
        a.f()
    } catch (_: Exception) {
        a.f()
    }.g().h()
    match (a.v) {
        case _ => a.f()
    }.g().h()
    synchronized(a.lock) {
        a.f()
    }.g().h()
    (a.b..c).g().h()
    a.f<T>().g()[a.k()].h()
    a
        .f(
            1,
            2
        )
        .g()
}

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %diag_json %f -o %output
// EXEC: %run %run_opt %output %run_args

class Context {}
type Delegate = (Context) -> Unit
interface Middleware {
    func invoke(context: Context, next: () -> Unit): Unit
}
class Concrete <: Middleware {
    public func invoke(context: Context, next: () -> Unit): Unit { next() }
}
class App {
    var calls: Int64 = 0
    public func use(middleware: (Delegate) -> Delegate) { calls += 1 }
    public func use(middleware: (Context, () -> Unit) -> Unit) {
        use {
            next => {
                context => middleware(context) { next(context) }
            }
        }
    }
    public func use<T>(middleware: T) where T <: Middleware {
        use { context, next => middleware.invoke(context, next) }
    }
}
main(): Int64 {
    let app = App()
    app.use(Concrete())
    return app.calls - 1
}

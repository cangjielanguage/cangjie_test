// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package stdx.effect

import std.collection.ArrayList

public open class Command<T> {
    public open func defaultImpl(): T {
        throw UnhandledCommandException()
    }
}

public class UnhandledCommandException <: Exception {
    public init() {
        super("Unhandled command: no enclosing handler handles this command.")
    }
    public init(message: String) {
        super(message)
    }
}

public enum ImmediateHandlerReturn<T> {
    | Result(T)
    | Exc(Exception)
    | Err(Error)
}

public class ImmediateFrameExceptionWrapper {
    public let frame: Option<HandlerFrame>
    public let exception: Exception
    public init(frame: Option<HandlerFrame>, exception: Exception) {
        this.frame = frame
        this.exception = exception
    }
}

public class ImmediateFrameErrorWrapper {
    public let frame: Option<HandlerFrame>
    public let error: Error
    public init(frame: Option<HandlerFrame>, error: Error) {
        this.frame = frame
        this.error = error
    }
}

public class ImmediateEarlyReturn {
    public let frame: Option<HandlerFrame>
    public let result: Any
    public init(frame: Option<HandlerFrame>, result: Any) {
        this.frame = frame
        this.result = result
    }
}

public open class HandlerFrame <: Equatable<HandlerFrame> {
    private static let activeFrame = ThreadLocal<Option<HandlerFrame>>()
    public var parent: Option<HandlerFrame> = None
    private let handlers = ArrayList<(Any) -> Option<ImmediateHandlerReturn<Any>>>()

    public static func getActiveFrame(): Option<HandlerFrame> {
        match (activeFrame.get()) {
            case Some(f) => f
            case None => None
        }
    }

    protected static func setActiveFrame(f: Option<HandlerFrame>): Unit {
        activeFrame.set(f)
    }

    public operator func ==(rhs: HandlerFrame): Bool {
        refEq(this, rhs)
    }

    public operator func !=(rhs: HandlerFrame): Bool {
        !refEq(this, rhs)
    }

    protected func addHandler(h: (Any) -> Option<ImmediateHandlerReturn<Any>>): Unit {
        handlers.add(h)
    }

    public static func perf<Cmd, R>(cmd: Cmd): R {
        var cur = getActiveFrame()
        while (let Some(frame) <- cur) {
            for (h in frame.handlers) {
                let saved = getActiveFrame()
                setActiveFrame(frame.parent)
                let res = try {
                    h(cmd)
                } finally {
                    setActiveFrame(saved)
                }
                if (let Some(ret) <- res) {
                    match (ret) {
                        case ImmediateHandlerReturn<Any>.Result(v) => return (v as R).getOrThrow()
                        case ImmediateHandlerReturn<Any>.Exc(e) => throw e
                        case ImmediateHandlerReturn<Any>.Err(err) => throw err
                    }
                }
            }
            cur = frame.parent
        }
        (cmd as Command<R>).getOrThrow().defaultImpl()
    }
}

public class ImmediateFrame<T> <: HandlerFrame {
    private let fn: () -> T
    private var finallyFn: Option<() -> Unit> = None

    public init(fn: () -> T) {
        this.fn = fn
    }

    public func setImmediateHandler<Cmd, R, Res>(handler: (Cmd) -> ImmediateHandlerReturn<R>): Unit {
        addHandler({ arg: Any =>
            if (let Some(c) <- (arg as Cmd)) {
                match (handler(c)) {
                    case ImmediateHandlerReturn<R>.Result(v) => Some(ImmediateHandlerReturn<Any>.Result(v))
                    case ImmediateHandlerReturn<R>.Exc(e) => Some(ImmediateHandlerReturn<Any>.Exc(e))
                    case ImmediateHandlerReturn<R>.Err(err) => Some(ImmediateHandlerReturn<Any>.Err(err))
                }
            } else {
                None
            }
        })
    }

    public func setFinally(fin: () -> Unit): Unit {
        this.finallyFn = Some(fin)
    }

    public func start(): T {
        let prev = HandlerFrame.getActiveFrame()
        this.parent = prev
        HandlerFrame.setActiveFrame(Some(this))
        try {
            return fn()
        } finally {
            HandlerFrame.setActiveFrame(prev)
            if (let Some(fin) <- finallyFn) {
                fin()
            }
        }
    }
}

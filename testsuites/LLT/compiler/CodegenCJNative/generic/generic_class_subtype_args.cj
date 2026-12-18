// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O2 %n.cj -o %n.%suffix
// RUN-EXEC-PIPE: %run %run_opt %n.%suffix %run_args | compare %f
// ASSERT: scan cast rejected

public interface I<T> {
    func get(): T
}

public class Box<T> <: I<T> {
    public let v: T
    public init(v: T) {
        this.v = v
    }
    public func get(): T {
        v
    }
}

func boxAsAny(x: Int64): Any {
    return Box<Int64>(x)
}

main(args: Array<String>): Int64 {
    let x = boxAsAny(args.size + 42)
    if (let Some(i) <- (x as I<String>)) {
        let s = i.get()
        println("cast ok, s.size=${s.size}")
        return 1
    }
    println("cast rejected")
    return 0
}

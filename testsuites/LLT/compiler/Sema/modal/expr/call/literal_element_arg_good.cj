// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output

struct P {
    var value: Int64 = 0
    init(this @local!) { exclave {} }
}

func takeTuple(value: (P, P) @local!) {}
func takeArray(value: Array<P> @local!) {}
func takeVArray(value: VArray<P, $1> @local!) {}

func internal() {
    takeTuple((P() @local!, P() @local!))
    takeArray([P() @local!])
    takeVArray([P() @local!])
}

func copyable(value: Int64 @local!) {
    takeCopyTuple((value, value))
    takeCopyArray([value])
    takeCopyVArray([value])
}

func takeCopyTuple(value: (Int64, Int64) @local!) {}
func takeCopyArray(value: Array<Int64> @local!) {}
func takeCopyVArray(value: VArray<Int64, $1> @local!) {}

main() {}

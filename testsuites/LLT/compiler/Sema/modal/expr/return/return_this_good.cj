// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output

class C {
    func source(this @local?): This @local? { return this }
    exclave func target(): This @local? { return this.source() }
    exclave func implicitTarget(): This @local? { return source() }
}

main() {
    let value = C()
    let _: C @local? = value.target()
    let _: C @local? = value.implicitTarget()
}

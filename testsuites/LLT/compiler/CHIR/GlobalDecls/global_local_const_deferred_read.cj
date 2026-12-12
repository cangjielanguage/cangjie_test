// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// ERRCHECK: %compiler %cmp_opt --output-type=staticlib -O0 %f -o %output
// ERRCHECK: %compiler %cmp_opt --output-type=staticlib -O2 %f -o %output
// ERRCHECK: %compiler %cmp_opt --output-type=staticlib -O2 -g %f -o %output
// ASSERT: scan-1 error: global/static variable 'text' is used before initialization during initializing 'closure'
// ASSERT: scan-1 1 error generated, 1 error printed.

// The initialization checker conservatively follows the returned local const closure.
var closure = holder()
const text = "ready"

func holder(): () -> String {
    const value = { => text }
    return value
}

main() {
    println(closure())
}

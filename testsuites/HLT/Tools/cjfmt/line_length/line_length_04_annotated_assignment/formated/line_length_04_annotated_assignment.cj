/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

@Deprecated["0123456789"]
let x = 1

@Deprecated["0123456789"]
let (a, b) = (1, 2)

let p =
  12345678901234567

@Deprecated["s"]
let q =
  12345678901234567

@Deprecated["0123456789"]
// macOS only
@When[os == "macOS"]
let t = 1

let pair = (1, 2)

@When[os == "macOS"]
/* Legacy names */
@Deprecated["s"]
// Keep both bindings
let (first, other) =
  pair

class A {
  @Deprecated["s"]
  let x = 12345678901234
  @Deprecated["s"]
  var y =
    123456789012345
}

main() {}

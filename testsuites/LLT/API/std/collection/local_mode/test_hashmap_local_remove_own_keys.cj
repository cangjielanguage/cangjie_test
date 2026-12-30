/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// LEVEL: 0
// EXEC: %compiler %local %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

import std.collection.*

main(): Unit {
    let map: HashMap<Int64, Int64> @local! = HashMap<Int64, Int64>() @local!
    let shared: HashMap<Int64, Int64> @local? = map
    let sharedKeys: EquatableCollection<Int64> @local? = shared.keys()
    map.add(1, 10)
    map.add(2, 20)
    map.add(3, 30)
    map.remove(all: sharedKeys)
    if (!map.isEmpty() || !sharedKeys.isEmpty()) {
        throw Exception("Removing the map's own shared key view must clear it")
    }

    let ownKeys: EquatableCollection<Int64> @local! = map.keys()
    map.add(4, 40)
    map.add(5, 50)
    map.remove(all: ownKeys)
    if (!map.isEmpty() || !ownKeys.isEmpty()) {
        throw Exception("Removing the map's own local key view must clear it")
    }
}

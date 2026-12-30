/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

import std.collection.*

func checkSet(set: Set<Int64>, other: Set<Int64>): Unit {
    set.add(all: [1, 2, 3])
    other.add(2)
    other.add(4)
    set.add(all: set)
    set.remove(all: other)
    if (set.size != 2 || !set.contains(1) || !set.contains(3) || other.size != 2) {
        throw Exception("Removing from another set must remove only matching elements")
    }

    set.remove(all: set)
    set.remove(all: set)
    set.add(5)
    if (set.size != 1 || !set.contains(5)) {
        throw Exception("Removing a set from itself must clear it and leave it reusable")
    }
}

func checkMap(map: Map<Int64, Int64>, other: Map<Int64, Int64>): Unit {
    map.add(all: [(1, 10), (2, 20), (3, 30)])
    other.add(all: [(2, 200), (4, 400)])
    map.remove(all: other.keys())
    if (map.size != 2 || map.get(1) != Some(10) || map.get(3) != Some(30) || other.size != 2) {
        throw Exception("Another map's key view must remove only matching entries")
    }

    let keys = map.keys()
    map.add(5, 50)
    map.remove(all: keys)
    if (!map.isEmpty() || !keys.isEmpty()) {
        throw Exception("Removing all keys from the map's own live view must clear it")
    }
    map.remove(all: keys)
    map.add(6, 60)
    if (map.size != 1 || map.get(6) != Some(60) || !keys.contains(6)) {
        throw Exception("A cleared map and its existing view must remain reusable")
    }
}

main(): Unit {
    checkSet(HashSet<Int64>(), HashSet<Int64>())
    checkSet(TreeSet<Int64>(), TreeSet<Int64>())
    checkMap(HashMap<Int64, Int64>(), HashMap<Int64, Int64>())
    checkMap(TreeMap<Int64, Int64>(), TreeMap<Int64, Int64>())
}

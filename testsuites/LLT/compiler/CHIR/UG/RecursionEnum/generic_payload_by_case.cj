// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

struct Node<T> {
    let child: Tree<T>
    let tag: Int64

    init(child: Tree<T>, tag: Int64) {
        this.child = child
        this.tag = tag
    }
}

enum Tree<T> {
    | Branch(Node<T>)
    | Leaf(T)
}

// For Tree<Node<Int64>>, Leaf holds a plain Node<Int64> even though Branch boxes its Node<T>.
func read(tree: Tree<Node<Int64>>): Int64 {
    match (tree) {
        case Leaf(node) =>
            match (node.child) {
                case Leaf(value) => node.tag + value
                case Branch(_) => -1
            }
        case Branch(node) => node.tag
    }
}

main(): Int64 {
    let leaf = Tree<Node<Int64>>.Leaf(Node<Int64>(Tree<Int64>.Leaf(7), 13))
    let branch = Tree<Node<Int64>>.Branch(Node<Node<Int64>>(leaf, 23))
    if (read(leaf) != 20) { return 1 }
    if (read(branch) != 23) { return 2 }
    return 0
}

// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan "DiagKind": "sema_global_var_used_before_initialization"
// ASSERT: scan global/static variable 'escapePoint' is used before initialization during initializing 'escapePoint'
 
enum Tree{
	Empty | Node(Tree,Tree)
}

var escapePoint: Tree = bottomUpTree(1)

func bottomUpTree(depth:UInt32):Tree{
  if (depth == 0) {
    return escapePoint
  }
  let t: Tree =  Node(bottomUpTree(depth - 1), bottomUpTree(depth - 1))
  escapePoint = t
  return t               
}

main(args: Array<String>) : Unit {
    bottomUpTree(10)
}

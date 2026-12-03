/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot assign to member of @local? value of non copy type

// gc-issue-1313-closure-member-assign-rejected: a local? member written through a closure stored in init is rejected
// A local? instance member may be written only inside init/~init scopes; storing a closure in init
// that writes this.y and calling it afterwards escapes that scope and must be rejected. Failure
// signal: if the assign check starts trusting the init-born closure again, the escaped write compiles
// and this case turns red.
// Steps:
//   1. Declare: class C with a local? constructor whose exclave body stores this.g = { => this.y = NC() }.
//   2. Trigger: main calls c.g() outside the constructor; compile the file.
//   3. Assert: compilation fails with "cannot assign to member of @local? value of non copy type outside its constructor and finalizer" (compile stage); mapped to the EXEC-PIPE-1 scan line.
struct NC { let v: Int64 = 0 }

class C {
    var y: NC
    var g: () -> Unit
    init(this @ local?) {
        exclave {
            this.y = NC()
            // escape through the closure
            this.g = { => 
                println("modifying...")
                this.y = NC() 
                println("modified")
            }
            println("init done")
        }
    }
}

main(): Unit { 
    let c = C()
    // invoking the closure performs the assignment here
    c.g()
}

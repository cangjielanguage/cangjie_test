// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux or Darwin or Windows) EXEC: %compiler %local %cmp_opt %disableFuncInlining %f -o %output
// (Linux or Darwin) RUN-EXEC: %run env cjEnableGC=2 cjEnableHeapVerify=3 MRT_LOG_HEAP_VERIFY=./local-roots.log %run_opt %output %run_args
// (Windows) RUN-EXEC: set "cjEnableGC=2" && set "cjEnableHeapVerify=3" && set "MRT_LOG_HEAP_VERIFY=.\local-roots.log" && %run %run_opt %output %run_args

import std.fs.*
import std.runtime.*

class Payload {
    var marker: Int64

    init(marker: Int64) {
        this.marker = marker
    }
}

class LocalRoot {
    demode var value: Payload

    exclave init(this @local!) {
        value = Payload(17) @~local
    }
}

func collect(): Unit {
    let before = getGCCount()
    for (_ in 0..200) {
        gc(heavy: true)
        sleep(5 * Duration.millisecond)
        if (getGCCount() > before) {
            return
        }
    }
    throw Exception("collection did not complete while the local roots were live")
}

main(): Unit {
    let outer: LocalRoot @local! = LocalRoot() @local!
    @local? func shareWithInner(root: LocalRoot @local?): Unit {
        let inner: LocalRoot @local! = LocalRoot() @local!
        root.value = inner.value
        collect()
        inner.value.marker = 29
        if (root.value.marker != 29) {
            throw Exception("two local roots lost their shared heap object")
        }
    }
    shareWithInner(outer)
    collect()
    if (outer.value.marker != 29) {
        throw Exception("outer root lost its heap object after inner scope exit")
    }
    let log = String.fromUtf8(File.readFrom("local-roots.log"))
    if (!log.contains("checkpoint=pre-GC passed complete=true errors=0") ||
        !log.contains("checkpoint=post-GC passed complete=true errors=0") || log.contains(" failed complete=")) {
        throw Exception("heap verification did not pass with live local roots")
    }
}

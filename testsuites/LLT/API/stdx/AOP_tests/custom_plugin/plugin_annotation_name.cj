// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package plugin_annotation_name

import stdx.chir.*
import stdx.plugin.*

@CHIRPlugin
class AnnotationNamePlugin {
    public override func run(pkg: Package): Bool {
        for (f in pkg.functions) {
            if (f.isImported() || f.isCompilerAdd()) { continue }
            if (f.srcCodeName == "original") {
                for (anno in f.customAnnoInstances) {
                    println("annotation name: ${anno.classSrcCodeName}")
                }
            }
            if (f.srcCodeName == "added") {
                f.customAnnoInstances = [CustomAnnoInstance("MyAnno")]
            } else if (f.srcCodeName == "ambiguous") {
                f.customAnnoInstances = [CustomAnnoInstance("Tag")]
            }
        }
        return true
    }
}

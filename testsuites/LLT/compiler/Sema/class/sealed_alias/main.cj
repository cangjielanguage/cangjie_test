// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ./sealib.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt sealib.cj -o sealib.%middle
// ERRCHECK: %compiler %cmp_opt sealib.%middle %f -o %output

import sealib.*

type ASC = SC

type ASI = SI

type ASC2 = ASC

class D <: ASC {
    public func f(): Int64 {
        3
    }
}

class E <: ASI {
    public func g(): Int64 {
        5
    }
}

class F <: ASC2 {
    public func f(): Int64 {
        7
    }
}

main(): Int64 {
    return 0
}

/* SCAN
error: cannot inherit imported 'sealed' class 'SC'
  ==> main.cj:19:7:
   | 
19 | class D <: ASC {
   |       ^    ~~~ sealed class declared in package 'sealib'
   | 

error: cannot implement imported 'sealed' interface 'SI'
  ==> main.cj:25:7:
   | 
25 | class E <: ASI {
   |       ^    ~~~ sealed interface declared in package 'sealib'
   | 

error: cannot inherit imported 'sealed' class 'SC'
  ==> main.cj:31:7:
   | 
31 | class F <: ASC2 {
   |       ^    ~~~~ sealed class declared in package 'sealib'
   | 

3 errors generated, 3 errors printed.
*/

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

func g<U>(arr: Array<U>) {
    println(arr.size)
}

// Unbound enum argument inside a generic function.
func h<T>(x: T) {
    g(None)
}

// Unbound enum argument inside a lambda in a generic function.
func h2<T>(x: T) {
    let l = {=> g(None)}
    l()
}

// Unbound enum argument inside a member function of a generic class.
class C<T> {
    func m() {
        g(None)
    }
}

// Unbound enum argument inside a generic extend.
class K<T> {}

extend<T> K<T> {
    func m() {
        g(None)
    }
}

// A user-defined generic enum instead of the built-in Option.
enum E<T> {
    | Empty
    | Item(T)
}

main(): Int64 {
    g(Empty)
    0
}

/* SCAN
error: generic type should be used with type argument
  ==> variadic_enum_unbound_scope.cj:15:7:
   | 
15 |     g(None)
   |       ^ 
   | 

error: generic type should be used with type argument
  ==> variadic_enum_unbound_scope.cj:20:19:
   | 
20 |     let l = {=> g(None)}
   |                   ^ 
   | 

error: generic type should be used with type argument
  ==> variadic_enum_unbound_scope.cj:27:11:
   | 
27 |         g(None)
   |           ^ 
   | 

error: generic type should be used with type argument
  ==> variadic_enum_unbound_scope.cj:36:11:
   | 
36 |         g(None)
   |           ^ 
   | 

error: generic type should be used with type argument
  ==> variadic_enum_unbound_scope.cj:47:7:
   | 
47 |     g(Empty)
   |       ^ 
   | 

5 errors generated, 5 errors printed.
*/

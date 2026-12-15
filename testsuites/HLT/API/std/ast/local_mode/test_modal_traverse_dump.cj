/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.ast.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

func typeModal(t: TypeNode): ModalInfo {
    match (t) {
        case p: PrimitiveType => p.modal
        case r: RefType => r.modal
        case q: QualifiedType => q.modal
        case pt: ParenType => pt.modal
        case tt: TupleType => tt.modal
        case st: ThisType => st.modal
        case ft: PrefixType => ft.modal
        case fnt: FuncType => fnt.modal
        case vt: VArrayType => vt.modal
        case _ => throw Exception("unreachable TypeNode subtype")
    }
}

// writes the modal through the concrete TypeNode subtype of t
func setTypeModal(t: TypeNode, info: ModalInfo): Unit {
    match (t) {
        case p: PrimitiveType => p.modal = info
        case r: RefType => r.modal = info
        case q: QualifiedType => q.modal = info
        case pt: ParenType => pt.modal = info
        case tt: TupleType => tt.modal = info
        case st: ThisType => st.modal = info
        case ft: PrefixType => ft.modal = info
        case fnt: FuncType => fnt.modal = info
        case vt: VArrayType => vt.modal = info
        case _ => ()
    }
}

class ModalCounter <: Visitor {
    public var modals: Int64 = 0
    public var receivers: Int64 = 0
    public var stopAtFunction: Bool = false
    public var stopAtModal: Bool = false
    public override func visit(_: FuncDecl): Unit {
        if (stopAtFunction) { breakTraverse() }
    }
    public override func visit(_: ModalInfo): Unit {
        modals++
        if (stopAtModal) { breakTraverse() }
    }
    public override func visit(_: ThisParam): Unit { receivers++ }
}

// traverses the node with a fresh ModalCounter and returns it for count asserts
func inspect(node: Node): ModalCounter {
    let visitor = ModalCounter()
    node.traverse(visitor)
    visitor
}

@Test
class Test_test_modal_traverse_dump {
    // a FuncDecl with a MODAL_HALF function modal and a MODAL_FULL receiver
    // modal reports both modals and visits its receiver exactly once
    @TestCase
    func funcDeclModalCounts(): Unit {
        let full = typeModal(parseType(cangjieLex("Value @local!")))
        let half = typeModal(parseType(cangjieLex("Value @local?")))
        let receiver = ThisParam()
        receiver.modal = full
        let function = FuncDecl(cangjieLex("func f() { 0 }"))
        function.modal = half
        function.thisParam = Some(receiver)
        let functionVisitor = inspect(function)
        @Expect(functionVisitor.modals, 2)
        @Expect(functionVisitor.receivers, 1)
    }

    // breakTraverse inside the FuncDecl visit skips the function's children
    @TestCase
    func breakTraverseSkipsChildren(): Unit {
        let full = typeModal(parseType(cangjieLex("Value @local!")))
        let half = typeModal(parseType(cangjieLex("Value @local?")))
        let receiver = ThisParam()
        receiver.modal = full
        let function = FuncDecl(cangjieLex("func f() { 0 }"))
        function.modal = half
        function.thisParam = Some(receiver)
        let stopped = ModalCounter()
        stopped.stopAtFunction = true
        function.traverse(stopped)
        @Expect(stopped.modals, 0)
        @Expect(stopped.receivers, 0)
    }

    // stopping on a modal leaf must not skip the function's other children
    @TestCase
    func modalLeafStopKeepsSiblings(): Unit {
        let full = typeModal(parseType(cangjieLex("Value @local!")))
        let half = typeModal(parseType(cangjieLex("Value @local?")))
        let receiver = ThisParam()
        receiver.modal = full
        let function = FuncDecl(cangjieLex("func f() { 0 }"))
        function.modal = half
        function.thisParam = Some(receiver)
        let leafStopped = ModalCounter()
        leafStopped.stopAtModal = true
        function.traverse(leafStopped)
        @Expect(leafStopped.modals, 2)
        @Expect(leafStopped.receivers, 1)
    }

    // a CallExpr with a MODAL_FULL modal reports one modal visit
    @TestCase
    func callExprModalCount(): Unit {
        let full = typeModal(parseType(cangjieLex("Value @local!")))
        let call = CallExpr(cangjieLex("f()"))
        call.modal = full
        let callVisitor = inspect(call)
        @Expect(callVisitor.modals, 1)
    }

    // a PrimitiveTypeExpr with a MODAL_FULL modal reports one modal visit
    @TestCase
    func primitiveExprModalCount(): Unit {
        let full = typeModal(parseType(cangjieLex("Value @local!")))
        let primitive = PrimitiveTypeExpr(cangjieLex("Int64"))
        primitive.modal = full
        let primitiveVisitor = inspect(primitive)
        @Expect(primitiveVisitor.modals, 1)
    }

    // every TypeNode subtype reports one modal visit once its modal is set
    @TestCase
    func typeNodeModalCounts(): Unit {
        let full = typeModal(parseType(cangjieLex("Value @local!")))
        let types: Array<TypeNode> = [PrimitiveType(), RefType(), QualifiedType(), ParenType(), TupleType(),
            ThisType(), PrefixType(), FuncType(), VArrayType()]
        for (t in types) {
            setTypeModal(t, full)
            let typeVisitor = inspect(t)
            @Expect(typeVisitor.modals, 1)
        }
    }

    // absent modal metadata introduces no visit
    @TestCase
    func absentModalNoVisit(): Unit {
        let empty = ModalCounter()
        parseType(cangjieLex("Value")).traverse(empty)
        @Expect(empty.modals, 0)
    }

    // the @~local modifier is visited as a modal
    @TestCase
    func notLocalModalVisited(): Unit {
        let notLocal = ModalCounter()
        parseType(cangjieLex("Value @~local")).traverse(notLocal)
        @Expect(notLocal.modals, 1)
    }
}

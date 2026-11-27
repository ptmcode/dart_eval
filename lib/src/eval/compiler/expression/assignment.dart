import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/expression/binary.dart';
import 'package:dart_eval/src/eval/compiler/expression/expression.dart';
import 'package:dart_eval/src/eval/compiler/helpers/invoke.dart';
import 'package:dart_eval/src/eval/compiler/variable.dart';

Variable compileAssignmentExpression(
  AssignmentExpression e,
  CompilerContext ctx, {
  Variable? cascadeTarget,
}) {
  final L = compileExpressionAsReference(
    e.leftHandSide,
    ctx,
    cascadeTarget: cascadeTarget,
  );

  if (e.operator.type == TokenType.QUESTION_QUESTION_EQ) {
    // `a ??= b` evaluates `b` (and assigns it) only when `a` is null, and the
    // expression's value is `a` after that.
    return compileShortCircuitWith(ctx, L.getValue(ctx), (ctx) {
      final R = compileExpression(
        e.rightHandSide,
        ctx,
        L.resolveType(ctx, forSet: true),
      ).boxIfNeeded(ctx);
      return L.setValue(ctx, R);
    }, '??');
  }

  final R = compileExpression(
    e.rightHandSide,
    ctx,
    L.resolveType(ctx, forSet: true),
  );

  if (e.operator.type == TokenType.EQ) {
    final set = R.type != L.resolveType(ctx, forSet: true)
        ? R.boxIfNeeded(ctx)
        : R;
    return L.setValue(ctx, set);
  } else {
    final method = e.operator.type.binaryOperatorOfCompoundAssignment!.lexeme;
    final V = L.getValue(ctx);
    final res = V.invoke(ctx, method, [R]).result;
    final set = res.type != L.resolveType(ctx, forSet: true)
        ? res.boxIfNeeded(ctx)
        : res;
    return L.setValue(ctx, set);
  }
}

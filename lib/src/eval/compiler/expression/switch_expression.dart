import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/src/eval/compiler/builtins.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/expression/expression.dart';
import 'package:dart_eval/src/eval/compiler/helpers/pattern_match.dart';
import 'package:dart_eval/src/eval/compiler/macros/branch.dart';
import 'package:dart_eval/src/eval/compiler/reference.dart';
import 'package:dart_eval/src/eval/compiler/statement/statement.dart';
import 'package:dart_eval/src/eval/compiler/type.dart';
import 'package:dart_eval/src/eval/compiler/variable.dart';

/// Compiles `switch (value) { pattern when guard => expression, ... }`: the
/// arms are tried in order and the first that matches provides the value.
Variable compileSwitchExpression(
  CompilerContext ctx,
  SwitchExpression e, [
  TypeRef? boundType,
]) {
  final slotName = '#switch@${e.offset}';
  ctx.setLocal(slotName, BuiltinValue().push(ctx));
  final slot = IdentifierReference(null, slotName);
  final value = compileExpression(e.expression, ctx).boxIfNeeded(ctx);
  final types = <TypeRef>{?boundType};

  void arms(CompilerContext ctx, int index) {
    if (index >= e.cases.length) return;
    final arm = e.cases[index];
    macroBranch(
      ctx,
      null,
      condition: (ctx) => compilePatternMatch(
        ctx,
        arm.guardedPattern.pattern,
        value,
        guard: arm.guardedPattern.whenClause,
      ),
      thenBranch: (ctx, rt) {
        final v = compileExpression(arm.expression, ctx, boundType);
        types.add(v.type);
        slot.setValue(ctx, v);
        return StatementInfo(-1);
      },
      elseBranch: index + 1 < e.cases.length
          ? (ctx, rt) {
              arms(ctx, index + 1);
              return StatementInfo(-1);
            }
          : null,
      resolveStateToThen: true,
      source: e,
    );
  }

  arms(ctx, 0);

  final result = slot.getValue(ctx).updated(ctx);
  return result.copyWith(
    type: TypeRef.commonBaseType(ctx, types).copyWith(boxed: result.boxed),
  );
}

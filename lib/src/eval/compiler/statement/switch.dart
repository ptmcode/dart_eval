import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/errors.dart';
import 'package:dart_eval/src/eval/compiler/expression/expression.dart';
import 'package:dart_eval/src/eval/compiler/helpers/invoke.dart';
import 'package:dart_eval/src/eval/compiler/helpers/pattern_match.dart';
import 'package:dart_eval/src/eval/compiler/macros/branch.dart';
import 'package:dart_eval/src/eval/compiler/model/label.dart';
import 'package:dart_eval/src/eval/compiler/statement/statement.dart';
import 'package:dart_eval/src/eval/compiler/type.dart';
import 'package:dart_eval/src/eval/compiler/variable.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';

StatementInfo compileSwitchStatement(
  SwitchStatement s,
  CompilerContext ctx,
  AlwaysReturnType? expectedReturnType,
) {
  final switchExpr = compileExpression(s.expression, ctx).boxIfNeeded(ctx);

  // Dart 3: a non-empty case ends at the end of its statements; there is no
  // fall-through to check for.
  final label = CompilerLabel(LabelType.switchCase, -1, (ctx) {
    final result = ctx.pushOp(JumpConstant.make(-1), JumpConstant.LEN);
    return result;
  });
  ctx.labels.add(label);

  final result = _compileSwitchCases(
    ctx,
    switchExpr,
    s.members,
    0,
    expectedReturnType,
    source: s,
  );

  ctx.labels.removeLast();
  ctx.resolveLabel(label);

  return result;
}

StatementInfo _compileSwitchCases(
  CompilerContext ctx,
  Variable switchExpr,
  List<SwitchMember> cases,
  int index,
  AlwaysReturnType? expectedReturnType, {
  AstNode? source,
}) {
  if (index >= cases.length) {
    // No more cases, return empty statement
    return StatementInfo(-1);
  }

  final currentCase = cases[index];

  // Handle default case
  if (currentCase is SwitchDefault) {
    return _executeSwitchBlock(ctx, currentCase.statements, expectedReturnType);
  }

  return macroBranch(
    ctx,
    expectedReturnType,
    condition: (ctx) {
      if (currentCase is SwitchCase) {
        final caseVar = compileExpression(currentCase.expression, ctx);
        return switchExpr.invoke(ctx, '==', [caseVar]).result;
      } else if (currentCase is SwitchPatternCase) {
        return compilePatternMatch(
          ctx,
          currentCase.guardedPattern.pattern,
          switchExpr,
          guard: currentCase.guardedPattern.whenClause,
        );
      } else {
        throw CompileError(
          'Unsupported switch case type: ${currentCase.runtimeType}',
          currentCase,
        );
      }
    },
    thenBranch: (ctx, expectedReturnType) {
      // Execute this case and following empty cases (Dart fall-through)
      return _executeMatchingCases(ctx, cases, index, expectedReturnType);
    },
    elseBranch: (ctx, expectedReturnType) {
      // Try next case
      return _compileSwitchCases(
        ctx,
        switchExpr,
        cases,
        index + 1,
        expectedReturnType,
      );
    },
    source: source,
  );
}

StatementInfo _executeMatchingCases(
  CompilerContext ctx,
  List<SwitchMember> cases,
  int startIndex,
  AlwaysReturnType? expectedReturnType,
) {
  var willAlwaysReturn = false;
  var willAlwaysThrow = false;
  var position = ctx.out.length;

  // Find the first case with statements starting from startIndex
  int executionIndex = startIndex;

  // Skip through empty cases (proper Dart fall-through)
  while (executionIndex < cases.length &&
      cases[executionIndex].statements.isEmpty) {
    executionIndex++;
  }

  // Execute the case with statements (if found)
  if (executionIndex < cases.length) {
    final member = cases[executionIndex];
    final stmtInfo = _executeSwitchBlock(
      ctx,
      member.statements,
      expectedReturnType,
    );
    willAlwaysReturn = stmtInfo.willAlwaysReturn;
    willAlwaysThrow = stmtInfo.willAlwaysThrow;
  }

  return StatementInfo(
    position,
    willAlwaysReturn: willAlwaysReturn,
    willAlwaysThrow: willAlwaysThrow,
  );
}

StatementInfo _executeSwitchBlock(
  CompilerContext ctx,
  List<Statement> statements,
  AlwaysReturnType? expectedReturnType,
) {
  var willAlwaysReturn = false;
  var willAlwaysThrow = false;
  final position = ctx.out.length;

  ctx.beginAllocScope();

  for (final stmt in statements) {
    final stmtInfo = compileStatement(stmt, expectedReturnType, ctx);

    if (stmtInfo.willAlwaysThrow) {
      willAlwaysThrow = true;
      break;
    }
    if (stmtInfo.willAlwaysReturn) {
      willAlwaysReturn = true;
      break;
    }
  }

  ctx.endAllocScope(popValues: !willAlwaysThrow && !willAlwaysReturn);

  return StatementInfo(
    position,
    willAlwaysReturn: willAlwaysReturn,
    willAlwaysThrow: willAlwaysThrow,
  );
}

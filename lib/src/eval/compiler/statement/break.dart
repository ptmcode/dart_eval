import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/errors.dart';
import 'package:dart_eval/src/eval/compiler/model/label.dart';
import 'package:dart_eval/src/eval/compiler/statement/statement.dart';

/// Pops the scopes of every label above [index] without emitting jumps.
/// Loops pop everything they own themselves, so only non-loop targets
/// (a switch or branch) need this.
void _leaveLabelsAbove(CompilerContext ctx, int index) {
  for (var i = ctx.labels.length - 1; i > index; i--) {
    final l = ctx.labels[i];
    if (l.type == LabelType.branch || l.type == LabelType.block) {
      l.cleanup(ctx);
    }
  }
}

/// Index in [CompilerContext.labels] of the loop named [name], or the
/// innermost loop when [name] is null. -1 when there is none.
int findLoopLabel(CompilerContext ctx, String? name) {
  return ctx.labels.lastIndexWhere(
    (l) => l.type == LabelType.loop && (name == null || l.names.contains(name)),
  );
}

StatementInfo compileBreakStatement(BreakStatement s, CompilerContext ctx) {
  final labelName = s.label?.name.lexeme;
  final currentState = ctx.saveState();

  if (labelName != null) {
    final index = findLoopLabel(ctx, labelName);
    if (index == -1) {
      throw CompileError(
        'Break label "$labelName" does not name an enclosing loop',
        s,
      );
    }
    final label = ctx.labels[index];
    final offset = label.cleanup(ctx);
    (ctx.labelReferences[label] ??= {}).add(offset);
    ctx.restoreState(currentState);
    return StatementInfo(-1);
  }

  // If we're inside a switch case, break is a no-op — the switch is compiled
  // as if/else branches, so control flow is already handled by macroBranch.
  final switchIndex = ctx.labels.lastIndexWhere(
    (label) => label.type == LabelType.switchCase,
  );
  final loopIndex = findLoopLabel(ctx, null);
  if (switchIndex != -1 && switchIndex > loopIndex) {
    return StatementInfo(-1);
  }

  var index = loopIndex;

  if (index == -1) {
    index = ctx.labels.lastIndexWhere(
      (label) => label.type == LabelType.branch,
    );
  }

  if (index == -1) {
    throw CompileError(
      'Cannot use \'break\' outside of a loop or switch context',
      s,
    );
  }

  if (ctx.labels[index].type != LabelType.loop) {
    _leaveLabelsAbove(ctx, index);
  }
  final label = ctx.labels[index];
  final offset = label.cleanup(ctx);
  (ctx.labelReferences[label] ??= {}).add(offset);
  ctx.restoreState(currentState);
  return StatementInfo(-1);
}

StatementInfo compileContinueStatement(
  ContinueStatement s,
  CompilerContext ctx,
) {
  final labelName = s.label?.name.lexeme;
  final index = findLoopLabel(ctx, labelName);
  if (index == -1) {
    throw CompileError(
      labelName == null
          ? 'Cannot use \'continue\' outside of a loop'
          : 'Continue label "$labelName" does not name an enclosing loop',
      s,
    );
  }
  final currentState = ctx.saveState();
  ctx.labels[index].emitContinue!(ctx);
  ctx.restoreState(currentState);
  return StatementInfo(-1);
}

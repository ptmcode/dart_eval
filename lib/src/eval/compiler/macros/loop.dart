import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/macros/macro.dart';
import 'package:dart_eval/src/eval/compiler/model/label.dart';
import 'package:dart_eval/src/eval/compiler/statement/statement.dart';
import 'package:dart_eval/src/eval/compiler/type.dart';
import 'package:dart_eval/src/eval/compiler/variable.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';

StatementInfo macroLoop(
  CompilerContext ctx,
  AlwaysReturnType? expectedReturnType, {
  required MacroStatementClosure body,
  MacroClosure? initialization,
  MacroVariableClosure? condition,
  MacroClosure? update,
  MacroClosure? after,
  bool alwaysLoopOnce = false,
  bool updateBeforeBody = false,
  Set<String> labelNames = const {},
}) {
  final outerScopeIndex = ctx.allocNest.length;
  ctx.beginAllocScope();

  if (initialization != null) {
    initialization(ctx);
  }

  /// Make a save-state of the box/unbox status of all locals
  final save = ctx.saveState();

  JumpIfFalse? rewriteCond;
  int? rewritePos;
  Variable? conditionResult;
  ContextSaveState? conditionSaveState;
  var loopStart = ctx.out.length;

  final innerScopeIndex = ctx.allocNest.length;
  ctx.beginAllocScope();

  if (!alwaysLoopOnce && condition != null) {
    conditionResult = condition(ctx).unboxIfNeeded(ctx);
    conditionSaveState = ctx.saveState();
    rewriteCond = JumpIfFalse.make(conditionResult.scopeFrameOffset, -1);
    rewritePos = ctx.pushOp(rewriteCond, JumpIfFalse.LEN);
  }

  var pops = ctx.peekAllocPops();

  if (update != null && updateBeforeBody) {
    update(ctx);
  }

  // `continue` jumps straight back to the loop start (re-checking the
  // condition) when nothing has to run between the body and the condition;
  // otherwise it jumps to a landing pad placed before the update/condition.
  final continueRestarts =
      updateBeforeBody || (!alwaysLoopOnce && update == null);
  final continueRefs = <int>[];

  final label = CompilerLabel(
    LabelType.loop,
    loopStart,
    (ctx) {
      // `break`: leave every scope the loop opened (and any nested inside
      // it), then jump past the loop.
      ctx.resolveBranchStateDiscontinuity(save);
      ctx.popScopesFrom(outerScopeIndex);
      return ctx.pushOp(JumpConstant.make(-1), JumpConstant.LEN);
    },
    names: labelNames,
    emitContinue: (ctx) {
      ctx.resolveBranchStateDiscontinuity(save);
      if (continueRestarts) {
        ctx.popScopesFrom(innerScopeIndex);
        ctx.pushOp(JumpConstant.make(loopStart), JumpConstant.LEN);
      } else {
        ctx.popScopesFrom(innerScopeIndex + 1);
        continueRefs.add(ctx.pushOp(JumpConstant.make(-1), JumpConstant.LEN));
      }
    },
  );

  ctx.labels.add(label);
  final statementResult = body(ctx, expectedReturnType);
  ctx.labels.removeLast();

  final hasContinue = !continueRestarts && continueRefs.isNotEmpty;
  if (hasContinue ||
      !(statementResult.willAlwaysThrow || statementResult.willAlwaysReturn)) {
    if (hasContinue) {
      ctx.resolveBranchStateDiscontinuity(save);
      for (final ref in continueRefs) {
        ctx.rewriteOp(ref, JumpConstant.make(ctx.out.length), 0);
      }
    }
    if (update != null && !updateBeforeBody) {
      update(ctx);
    }

    /// For do-while type loops, execute the condition check after the body
    if (alwaysLoopOnce && condition != null) {
      conditionResult = condition(ctx).unboxIfNeeded(ctx);
      rewriteCond = JumpIfFalse.make(conditionResult.scopeFrameOffset, -1);
      rewritePos = ctx.pushOp(rewriteCond, JumpIfFalse.LEN);
    }

    ctx.endAllocScope();

    /// Box/unbox variables that were declared outside the loop and changed in
    /// the loop body to match the save state
    ctx.resolveBranchStateDiscontinuity(save);

    ctx.pushOp(JumpConstant.make(loopStart), JumpConstant.LEN);
  } else {
    pops = 0;
  }

  if (rewritePos != null) {
    ctx.rewriteOp(
      rewritePos,
      JumpIfFalse.make(conditionResult!.scopeFrameOffset, ctx.out.length),
      0,
    );
  }

  if (conditionSaveState != null) {
    ctx.restoreBoxingState(conditionSaveState);
    ctx.resolveBranchStateDiscontinuity(save);
  }

  if (after != null) {
    after(ctx);
  }

  ctx.endAllocScope(popAdjust: pops);
  ctx.resolveLabel(label);

  return statementResult;
}

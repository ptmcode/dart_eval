import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/src/eval/compiler/builtins.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/macros/branch.dart';
import 'package:dart_eval/src/eval/compiler/model/label.dart';
import 'package:dart_eval/src/eval/compiler/statement/block.dart';
import 'package:dart_eval/src/eval/compiler/statement/statement.dart';
import 'package:dart_eval/src/eval/compiler/type.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';
import 'package:dart_eval/src/eval/shared/types.dart';

import '../variable.dart';

StatementInfo compileTryStatement(
  TryStatement s,
  CompilerContext ctx,
  AlwaysReturnType? expectedReturnType,
) {
  int jumpOver = -1;
  if (s.finallyBlock != null) {
    final loc = ctx.pushOp(PushFinally.make(-1), PushFinally.LEN);
    ctx.pushOp(PushReturnFromCatch.make(), PushReturnFromCatch.LEN);
    final beforeFinallyState = ctx.saveState();
    ctx.beginAllocScope();
    final bodyInfo = compileBlock(s.finallyBlock!, expectedReturnType, ctx);
    if (!bodyInfo.willAlwaysReturn && !bodyInfo.willAlwaysThrow) {
      // Code after the `try` assumes the boxing state the locals had before
      // it; the finally block may have changed it.
      ctx.resolveBranchStateDiscontinuity(beforeFinallyState);

      /// If the finally block doesn't return, we may need to return the value from the try block
      ctx.pushOp(Return.make(-2), Return.LEN);
    }
    ctx.endAllocScope(popValues: true);
    jumpOver = ctx.pushOp(JumpConstant.make(-1), JumpConstant.LEN);
    ctx.rewriteOp(loc, PushFinally.make(ctx.out.length), 0);
  }

  final tryOp = ctx.pushOp(Try.make(-1), Try.LEN);

  final initialState = ctx.saveState();

  ctx.beginAllocScope();
  ctx.labels.add(SimpleCompilerLabel());
  final hasFinally = s.finallyBlock != null;
  if (hasFinally) ctx.tryFinallyDepth++;
  final bodyInfo = compileBlock(s.body, expectedReturnType, ctx);
  if (hasFinally) ctx.tryFinallyDepth--;
  ctx.labels.removeLast();
  ctx.endAllocScope();

  ctx.resolveBranchStateDiscontinuity(initialState);

  // Only a `try` with catch clauses registered a catch handler to remove.
  if (s.catchClauses.isNotEmpty) {
    ctx.pushOp(PopCatch.make(), PopCatch.LEN);
  }

  if (s.finallyBlock == null) {
    jumpOver = ctx.pushOp(JumpConstant.make(-1), JumpConstant.LEN);
  } else {
    ctx.pushOp(Return.make(-3), JumpConstant.LEN);
  }

  ctx.rewriteOp(
    tryOp,
    Try.make(s.catchClauses.isNotEmpty ? ctx.out.length : -1),
    0,
  );

  var catchInfo = StatementInfo(-1);
  if (s.catchClauses.isNotEmpty) {
    final state = ctx.saveState();
    ctx.beginAllocScope();
    ctx.pushOp(PushReturnValue.make(), PushReturnValue.LEN);
    final v = Variable.alloc(ctx, CoreTypes.dynamic.ref(ctx));
    ctx.caughtExceptions.add(v);
    if (hasFinally) ctx.tryFinallyDepth++;
    catchInfo = _compileCatchClause(
      ctx,
      s.catchClauses,
      0,
      v,
      expectedReturnType,
    );
    if (hasFinally) ctx.tryFinallyDepth--;
    ctx.caughtExceptions.removeLast();
    ctx.endAllocScope();
    ctx.resolveBranchStateDiscontinuity(state);
    if (s.finallyBlock != null) {
      ctx.pushOp(Return.make(-3), Return.LEN);
    }
  }

  final catchJumpOver = s.catchClauses.isNotEmpty && s.finallyBlock == null
      ? ctx.pushOp(JumpConstant.make(-1), JumpConstant.LEN)
      : -1;

  ctx.rewriteOp(jumpOver, JumpConstant.make(ctx.out.length), 0);
  if (catchJumpOver != -1) {
    ctx.rewriteOp(catchJumpOver, JumpConstant.make(ctx.out.length), 0);
  }

  return bodyInfo | catchInfo.copyWith(willAlwaysThrow: false);
}

// Catch clauses are compiled into a single effective catch clause
// with a series of branches to check types for 'on' clauses.
/// `catch (e, st)`: `st` is a stack trace of the interpreter at the point of
/// the catch (the interpreter keeps no Dart stack trace for the original
/// error); it can be named, printed and passed around.
void _bindStackTrace(CompilerContext ctx, CatchClause clause) {
  final st = clause.stackTraceParameter;
  if (st == null) return;
  final index =
      ctx.bridgeStaticFunctionIndices[ctx
          .libraryMap['dart:core']]?['StackTrace.current*g'];
  Variable value;
  if (index == null) {
    value = BuiltinValue()
        .push(ctx)
        .boxIfNeeded(ctx)
        .copyWith(type: CoreTypes.dynamic.ref(ctx).copyWith(boxed: true));
  } else {
    ctx.pushOp(InvokeExternal.make(index), InvokeExternal.LEN);
    ctx.pushOp(PushReturnValue.make(), PushReturnValue.LEN);
    value = Variable.alloc(
      ctx,
      CoreTypes.dynamic.ref(ctx).copyWith(boxed: true),
    );
  }
  ctx.setLocal(st.name.lexeme, value);
}

StatementInfo _compileCatchClause(
  CompilerContext ctx,
  List<CatchClause> clauses,
  int index,
  Variable exceptionVar,
  AlwaysReturnType? expectedReturnType,
) {
  final catchClause = clauses[index];
  final exceptionType = catchClause.exceptionType;

  if (exceptionType == null) {
    ctx.setLocal(catchClause.exceptionParameter!.name.lexeme, exceptionVar);
    _bindStackTrace(ctx, catchClause);
    return compileBlock(catchClause.body, expectedReturnType, ctx);
  }
  final slot = TypeRef.fromAnnotation(ctx, ctx.library, exceptionType);
  return macroBranch(
    ctx,
    expectedReturnType,
    condition: (ctx) {
      ctx.pushOp(
        IsType.make(
          exceptionVar.scopeFrameOffset,
          ctx.typeRefIndexMap[slot]!,
          false,
        ),
        IsType.length,
      );
      return Variable.alloc(
        ctx,
        CoreTypes.bool.ref(ctx).copyWith(boxed: false),
      );
    },
    thenBranch: (ctx, expectedReturnType) {
      if (catchClause.exceptionParameter != null) {
        ctx.setLocal(
          catchClause.exceptionParameter!.name.lexeme,
          exceptionVar.copyWith(type: slot),
        );
      }
      _bindStackTrace(ctx, catchClause);
      return compileBlock(catchClause.body, expectedReturnType, ctx);
    },
    elseBranch: clauses.length <= index + 1
        ? null
        : (ctx, expectedReturnType) {
            return _compileCatchClause(
              ctx,
              clauses,
              index + 1,
              exceptionVar,
              expectedReturnType,
            );
          },
    source: catchClause,
  );
}

///

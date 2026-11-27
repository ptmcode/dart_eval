import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:dart_eval/src/eval/compiler/builtins.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/errors.dart';
import 'package:dart_eval/src/eval/compiler/expression/binary.dart';
import 'package:dart_eval/src/eval/compiler/expression/expression.dart';
import 'package:dart_eval/src/eval/compiler/helpers/invoke.dart';
import 'package:dart_eval/src/eval/compiler/helpers/pattern.dart';
import 'package:dart_eval/src/eval/compiler/reference.dart';
import 'package:dart_eval/src/eval/compiler/type.dart';
import 'package:dart_eval/src/eval/compiler/variable.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';

/// Compiles a refutable pattern (as in `switch`, `if (x case ...)`, or a
/// switch expression arm) into a boolean test of [value], optionally followed
/// by a `when` [guard].
///
/// The variables the pattern declares are allocated up front in the current
/// scope, so they stay valid for the guard and for the code the pattern
/// guards, and are assigned while the test runs. Every sub-test only runs
/// when the ones before it passed, so a list pattern never reads an element
/// of a list that is too short.
Variable compilePatternMatch(
  CompilerContext ctx,
  DartPattern pattern,
  Variable value, {
  WhenClause? guard,
}) {
  final names = <String>{};
  _collectVariables(pattern, names);
  for (final name in names) {
    ctx.pushOp(PushNull.make(), PushNull.LEN);
    ctx.setLocal(
      name,
      Variable.alloc(ctx, CoreTypes.dynamic.ref(ctx).copyWith(boxed: true)),
    );
  }

  var matched = _test(ctx, pattern, value.boxIfNeeded(ctx));
  if (guard != null) {
    matched = _and(
      ctx,
      matched,
      (ctx) => compileExpression(guard.expression, ctx),
    );
  }
  return matched;
}

void _collectVariables(ListPatternElement? p, Set<String> out) {
  switch (p) {
    case DeclaredVariablePattern():
      out.add(p.name.lexeme);
    case ListPattern():
      for (final e in p.elements) {
        _collectVariables(e, out);
      }
    case MapPattern():
      for (final e in p.elements) {
        if (e is MapPatternEntry) _collectVariables(e.value, out);
        if (e is RestPatternElement) _collectVariables(e.pattern, out);
      }
    case RecordPattern():
      for (final f in p.fields) {
        _collectVariables(f.pattern, out);
      }
    case ObjectPattern():
      for (final f in p.fields) {
        _collectVariables(f.pattern, out);
      }
    case LogicalAndPattern():
      _collectVariables(p.leftOperand, out);
      _collectVariables(p.rightOperand, out);
    case LogicalOrPattern():
      _collectVariables(p.leftOperand, out);
      _collectVariables(p.rightOperand, out);
    case NullCheckPattern():
      _collectVariables(p.pattern, out);
    case NullAssertPattern():
      _collectVariables(p.pattern, out);
    case CastPattern():
      _collectVariables(p.pattern, out);
    case ParenthesizedPattern():
      _collectVariables(p.pattern, out);
    case RestPatternElement():
      _collectVariables(p.pattern, out);
    default:
      break;
  }
}

/// A copy of [V] in a slot of its own. Operators may unbox their operand in
/// place, which must not change the matched value other tests still read.
Variable _copy(CompilerContext ctx, Variable V) {
  ctx.pushOp(PushNull.make(), PushNull.LEN);
  final copy = Variable.alloc(ctx, V.type);
  ctx.pushOp(
    CopyValue.make(copy.scopeFrameOffset, V.scopeFrameOffset),
    CopyValue.LEN,
  );
  return copy;
}

Variable _true(CompilerContext ctx) => BuiltinValue(boolval: true).push(ctx);

Variable _and(
  CompilerContext ctx,
  Variable left,
  Variable Function(CompilerContext ctx) right,
) => compileShortCircuitWith(ctx, left, right, '&&');

Variable _or(
  CompilerContext ctx,
  Variable left,
  Variable Function(CompilerContext ctx) right,
) => compileShortCircuitWith(ctx, left, right, '||');

/// Stores [value] in the slot of the pattern variable [name].
void _bind(CompilerContext ctx, String name, Variable value, TypeRef? type) {
  final slot = ctx.lookupLocal(name)!;
  final boxed = value.boxIfNeeded(ctx);
  ctx.pushOp(
    CopyValue.make(slot.scopeFrameOffset, boxed.scopeFrameOffset),
    CopyValue.LEN,
  );
  ctx.setLocal(
    name,
    slot.copyWith(type: (type ?? boxed.type).copyWith(boxed: true)),
    frame: slot.frameIndex,
  );
}

Variable _test(CompilerContext ctx, DartPattern pattern, Variable V) {
  switch (pattern) {
    case ConstantPattern():
      final constant = compileExpression(pattern.expression, ctx);
      return _copy(ctx, V).invoke(ctx, '==', [constant]).result;
    case RelationalPattern():
      final operand = compileExpression(pattern.operand, ctx);
      final operator =
          binaryOpMap[pattern.operator.type] ??
          (throw CompileError(
            'Unknown relational operator ${pattern.operator.type}',
            pattern,
          ));
      return _copy(ctx, V).invoke(ctx, operator, [operand]).result;
    case WildcardPattern():
      final type = pattern.type;
      return type == null
          ? _true(ctx)
          : patternTypeTest(
              ctx,
              TypeRef.fromAnnotation(ctx, ctx.library, type),
              V,
            );
    case DeclaredVariablePattern():
      final name = pattern.name.lexeme;
      final typeNode = pattern.type;
      if (typeNode == null) {
        _bind(ctx, name, V, V.type);
        return _true(ctx);
      }
      final type = TypeRef.fromAnnotation(ctx, ctx.library, typeNode);
      final isType = patternTypeTest(ctx, type, V);
      return _and(ctx, isType, (ctx) {
        _bind(ctx, name, V, type);
        return _true(ctx);
      });
    case AssignedVariablePattern():
      IdentifierReference(null, pattern.name.lexeme).setValue(ctx, V);
      return _true(ctx);
    case ParenthesizedPattern():
      return _test(ctx, pattern.pattern, V);
    case LogicalAndPattern():
      return _and(
        ctx,
        _test(ctx, pattern.leftOperand, V),
        (ctx) => _test(ctx, pattern.rightOperand, V),
      );
    case LogicalOrPattern():
      return _or(
        ctx,
        _test(ctx, pattern.leftOperand, V),
        (ctx) => _test(ctx, pattern.rightOperand, V),
      );
    case NullCheckPattern():
      return _and(
        ctx,
        _notNull(ctx, V),
        (ctx) => _test(ctx, pattern.pattern, V),
      );
    case NullAssertPattern():
      return _and(
        ctx,
        _notNull(ctx, V),
        (ctx) => _test(ctx, pattern.pattern, V),
      );
    case CastPattern():
      final type = TypeRef.fromAnnotation(ctx, ctx.library, pattern.type);
      return _test(
        ctx,
        pattern.pattern,
        V.copyWith(type: type.copyWith(boxed: true)),
      );
    case ListPattern():
      return _testList(ctx, pattern, V);
    case MapPattern():
      return _testMap(ctx, pattern, V);
    case RecordPattern():
      var positional = 1;
      var result = _true(ctx);
      for (final field in pattern.fields) {
        final name = field.effectiveName ?? '\$${positional++}';
        result = _and(
          ctx,
          result,
          (ctx) => _test(ctx, field.pattern, V.getProperty(ctx, name)),
        );
      }
      return result;
    case ObjectPattern():
      final type = TypeRef.fromAnnotation(ctx, ctx.library, pattern.type);
      final typed = V.copyWith(type: type.copyWith(boxed: true));
      var result = patternTypeTest(ctx, type, V);
      for (final field in pattern.fields) {
        final name =
            field.effectiveName ??
            (field.pattern is DeclaredVariablePattern
                ? (field.pattern as DeclaredVariablePattern).name.lexeme
                : throw CompileError(
                    'Cannot tell which getter of $type to read',
                    field,
                  ));
        result = _and(
          ctx,
          result,
          (ctx) => _test(ctx, field.pattern, typed.getProperty(ctx, name)),
        );
      }
      return result;
  }
}

Variable _notNull(CompilerContext ctx, Variable V) =>
    V.invoke(ctx, '!=', [BuiltinValue().push(ctx)]).result;

Variable _testList(CompilerContext ctx, ListPattern pattern, Variable V) {
  final elements = pattern.elements;
  final restIndex = elements.indexWhere((e) => e is RestPatternElement);
  final fixed = restIndex >= 0 ? elements.length - 1 : elements.length;
  final listType = CoreTypes.list.ref(ctx);

  Variable length(CompilerContext ctx) => V.getProperty(ctx, 'length');

  var result = patternTypeTest(ctx, listType, V);
  result = _and(ctx, result, (ctx) {
    final bound = BuiltinValue(intval: fixed).push(ctx);
    return length(
      ctx,
    ).invoke(ctx, restIndex >= 0 ? '>=' : '==', [bound]).result;
  });

  for (var i = 0; i < elements.length; i++) {
    final element = elements[i];
    if (element is RestPatternElement) {
      final restPattern = element.pattern;
      if (restPattern == null) continue;
      result = _and(ctx, result, (ctx) {
        final tail = elements.length - 1 - i;
        final start = BuiltinValue(intval: i).push(ctx);
        final end = length(
          ctx,
        ).invoke(ctx, '-', [BuiltinValue(intval: tail).push(ctx)]).result;
        return _test(
          ctx,
          restPattern,
          V.invoke(ctx, 'sublist', [start, end]).result,
        );
      });
      continue;
    }
    if (element is! DartPattern) {
      throw CompileError('Unsupported list pattern element', element);
    }
    result = _and(ctx, result, (ctx) {
      final Variable index;
      if (restIndex >= 0 && i > restIndex) {
        // After the rest element: counted from the end.
        index = length(ctx).invoke(ctx, '-', [
          BuiltinValue(intval: elements.length - i).push(ctx),
        ]).result;
      } else {
        index = BuiltinValue(intval: i).push(ctx);
      }
      return _test(ctx, element, IndexedReference(V, index).getValue(ctx));
    });
  }
  return result;
}

Variable _testMap(CompilerContext ctx, MapPattern pattern, Variable V) {
  var result = patternTypeTest(ctx, CoreTypes.map.ref(ctx), V);
  for (final element in pattern.elements) {
    if (element is! MapPatternEntry) continue;
    result = _and(ctx, result, (ctx) {
      final key = compileExpression(element.key, ctx).boxIfNeeded(ctx);
      return V.invoke(ctx, 'containsKey', [key]).result;
    });
    result = _and(ctx, result, (ctx) {
      final key = compileExpression(element.key, ctx).boxIfNeeded(ctx);
      return _test(ctx, element.value, IndexedReference(V, key).getValue(ctx));
    });
  }
  return result;
}

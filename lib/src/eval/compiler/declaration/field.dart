import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:dart_eval/src/eval/compiler/builtins.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/errors.dart';
import 'package:dart_eval/src/eval/compiler/expression/expression.dart';
import 'package:dart_eval/src/eval/compiler/scope.dart';
import 'package:dart_eval/src/eval/compiler/type.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';

void compileFieldDeclaration(
  int fieldIndex,
  FieldDeclaration d,
  CompilerContext ctx,
  Declaration parent,
) {
  final parentName = switch (parent) {
    ClassDeclaration() => parent.namePart.typeName.lexeme,
    EnumDeclaration() => parent.namePart.typeName.lexeme,
    Declaration() => throw UnimplementedError(),
  };

  var fieldIndex0 = fieldIndex;
  for (final field in d.fields.variables) {
    final fieldName = field.name.lexeme;
    if (d.isStatic) {
      final initializer = field.initializer;
      TypeRef? type;
      final specifiedType = d.fields.type;
      if (specifiedType != null) {
        type = TypeRef.fromAnnotation(ctx, ctx.library, specifiedType);
      }
      if (initializer != null) {
        final pos = beginMethod(ctx, field, field.offset, '$fieldName*i');
        ctx.beginAllocScope();
        var V = compileExpression(initializer, ctx, type);
        if (type != null) {
          if (!V.type.isAssignableTo(ctx, type)) {
            throw CompileError(
              'Static field $parentName.$fieldName of inferred type ${V.type} '
              'does not conform to type $type',
            );
          }
        } else {
          type = V.type;
        }
        if (!type.isUnboxedAcrossFunctionBoundaries) {
          V = V.boxIfNeeded(ctx);
          type = type.copyWith(boxed: true);
        } else {
          V = V.unboxIfNeeded(ctx);
          type = type.copyWith(boxed: false);
        }
        final name = '$parentName.$fieldName';
        final index = ctx.topLevelGlobalIndices[ctx.library]![name]!;
        ctx.pushOp(SetGlobal.make(index, V.scopeFrameOffset), SetGlobal.LEN);
        ctx.topLevelVariableInferredTypes[ctx.library]![name] = type;
        ctx.topLevelGlobalInitializers[ctx.library]![name] = pos;
        ctx.runtimeGlobalInitializerMap[index] = pos;
        ctx.pushOp(Return.make(V.scopeFrameOffset), Return.LEN);
        ctx.endAllocScope(popValues: false);
      } else {
        // No initializer: the field starts out null. The global still needs
        // an initializer routine, or its first read would run whatever code
        // happens to sit at offset 0.
        final name = '$parentName.$fieldName';
        final pos = beginMethod(ctx, field, field.offset, '$fieldName*i');
        final V = BuiltinValue().push(ctx).boxIfNeeded(ctx);
        final index = ctx.topLevelGlobalIndices[ctx.library]![name]!;
        ctx.pushOp(SetGlobal.make(index, V.scopeFrameOffset), SetGlobal.LEN);
        ctx.pushOp(Return.make(V.scopeFrameOffset), Return.LEN);
        ctx.topLevelGlobalInitializers[ctx.library]![name] = pos;
        ctx.runtimeGlobalInitializerMap[index] = pos;
        ctx.topLevelVariableInferredTypes[ctx.library]![name] =
            (type ?? CoreTypes.dynamic.ref(ctx)).copyWith(boxed: true);
      }
    } else {
      final pos = beginMethod(ctx, d, d.offset, '$parentName.$fieldName (get)');
      ctx.pushOp(
        PushObjectPropertyImpl.make(0, fieldIndex0),
        PushObjectPropertyImpl.length,
      );
      ctx.pushOp(Return.make(1), Return.LEN);
      ctx.instanceDeclarationPositions[ctx
              .library]![parentName]![0][fieldName] =
          pos;
      ctx.instanceGetterIndices[ctx.library]![parentName]![fieldName] =
          fieldIndex0;

      // A `late final` field without an initializer is assigned later, once.
      final assignedLater = field.isLate && field.initializer == null;
      if (!(field.isFinal || field.isConst) || assignedLater) {
        final setterPos = beginMethod(
          ctx,
          d,
          d.offset,
          '$parentName.$fieldName (set)',
        );
        ctx.pushOp(
          SetObjectPropertyImpl.make(0, fieldIndex0, 1),
          SetObjectPropertyImpl.length,
        );
        ctx.pushOp(Return.make(1), Return.LEN);
        ctx.instanceDeclarationPositions[ctx
                .library]![parentName]![1][fieldName] =
            setterPos;
      }

      fieldIndex0++;
    }
  }
}

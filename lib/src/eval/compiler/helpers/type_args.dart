import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:dart_eval/src/eval/compiler/builtins.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/type.dart';
import 'package:dart_eval/src/eval/compiler/variable.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';

/// Appends the explicit type arguments of a call to a bridged function to its
/// argument list, for the generic parameters that ask for them
/// (`BridgeGenericParam.passTypeArgument`). Call it right after the ordinary
/// arguments have been pushed.
void pushBridgeTypeArguments(
  CompilerContext ctx,
  BridgeFunctionDef function,
  TypeArgumentList? typeArguments,
) {
  var index = 0;
  Variable? $null;
  for (final param in function.generics.values) {
    final position = index++;
    if (!param.passTypeArgument) continue;
    final written =
        typeArguments != null && position < typeArguments.arguments.length
        ? typeArguments.arguments[position]
        : null;
    final Variable v;
    if (written == null) {
      $null ??= BuiltinValue().push(ctx);
      v = $null;
    } else {
      final type = TypeRef.fromAnnotation(ctx, ctx.library, written);
      ctx.pushOp(
        PushConstantType.make(type.toRuntimeType(ctx).type),
        PushConstantType.LEN,
      );
      v = Variable.alloc(ctx, CoreTypes.type.ref(ctx));
    }
    ctx.pushOp(PushArg.make(v.scopeFrameOffset), PushArg.LEN);
  }
}

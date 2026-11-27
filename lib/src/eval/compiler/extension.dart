import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/compiler/errors.dart';
import 'package:dart_eval/src/eval/compiler/expression/expression.dart';
import 'package:dart_eval/src/eval/compiler/expression/method_invocation.dart';
import 'package:dart_eval/src/eval/compiler/helpers/argument_list.dart';
import 'package:dart_eval/src/eval/compiler/helpers/fpl.dart';
import 'package:dart_eval/src/eval/compiler/helpers/return.dart';
import 'package:dart_eval/src/eval/compiler/offset_tracker.dart';
import 'package:dart_eval/src/eval/compiler/scope.dart';
import 'package:dart_eval/src/eval/compiler/statement/block.dart';
import 'package:dart_eval/src/eval/compiler/statement/statement.dart';
import 'package:dart_eval/src/eval/compiler/util.dart';
import 'package:dart_eval/src/eval/compiler/type.dart';
import 'package:dart_eval/src/eval/compiler/variable.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';

/// One extension member the compiler knows about: either written in
/// interpreted code (`extension X on T { ... }`) or declared by a plugin
/// ([BridgeExtensionDef]).
class ExtensionMemberInfo {
  ExtensionMemberInfo.source({
    required this.library,
    required this.extensionName,
    required ExtensionDeclaration extension,
    required MethodDeclaration member,
  }) : extensionDecl = extension,
       method = member,
       bridgeDef = null,
       bridgeMember = null,
       bridgeIsGetter = false;

  ExtensionMemberInfo.bridge({
    required this.library,
    required BridgeExtensionDef def,
    required String name,
    required bool getter,
  }) : extensionDecl = null,
       method = null,
       bridgeDef = def,
       bridgeMember = name,
       bridgeIsGetter = getter,
       extensionName = '#ext';

  /// Library index the extension lives in.
  final int library;
  final String extensionName;
  final ExtensionDeclaration? extensionDecl;
  final MethodDeclaration? method;
  final BridgeExtensionDef? bridgeDef;
  final String? bridgeMember;
  final bool bridgeIsGetter;

  bool get isBridge => bridgeDef != null;

  /// Key of the member in the extension: `name`, `name*g` or `name*s`.
  String get memberKey {
    final m = method;
    if (m == null) return '$bridgeMember${bridgeIsGetter ? '*g' : ''}';
    final n = m.name.lexeme;
    return m.isGetter
        ? '$n*g'
        : m.isSetter
        ? '$n*s'
        : n;
  }

  /// The name under which the declaring library exposes the extension; the
  /// extension only applies in libraries that can see it.
  String get visibleName =>
      isBridge ? bridgeExtensionVisibleName(bridgeDef!) : extensionName;

  /// Name of the compiled function (see [compileExtensionMember]).
  String get functionKey => '$extensionName.$memberKey';

  /// The receiver type, with type arguments erased.
  TypeRef onType(CompilerContext ctx) {
    final def = bridgeDef;
    final TypeRef t;
    if (def != null) {
      t = TypeRef.fromBridgeTypeRef(ctx, def.onType);
    } else {
      final on = extensionDecl!.onClause?.extendedType;
      if (on == null) return CoreTypes.object.ref(ctx);
      t = TypeRef.fromAnnotation(ctx, library, on);
    }
    return t.copyWith(specifiedTypeArgs: const [], nullable: false);
  }
}

/// Name of a [BridgeExtensionDef] among the declarations of its library.
String bridgeExtensionVisibleName(BridgeExtensionDef def) =>
    '#ext:${def.onType.spec!.name}@${def.hashCode}';

/// A name for an unnamed extension that is unique within its library.
String extensionNameOf(ExtensionDeclaration d) =>
    d.name?.lexeme ?? '#ext@${d.offset}';

/// Whether [type] already has a member (field, getter or method) called
/// [name]; such a member wins over any extension.
bool _hasOwnMember(CompilerContext ctx, TypeRef type, String name) {
  try {
    if (TypeRef.lookupFieldType(ctx, type, name) != null) return true;
  } catch (_) {}
  try {
    resolveInstanceMethod(ctx, type, name);
    return true;
  } catch (_) {
    return false;
  }
}

/// The extension member to use for [name] on a receiver of static type
/// [type], or null when the type has such a member itself or no applicable
/// extension declares one.
ExtensionMemberInfo? findExtensionMember(
  CompilerContext ctx,
  TypeRef type,
  String name, {
  bool getter = false,
}) {
  if (type == CoreTypes.dynamic.ref(ctx)) return null;
  final candidates = ctx.extensionMembers[getter ? '$name*g' : name];
  if (candidates == null || candidates.isEmpty) return null;
  final applicable = <(ExtensionMemberInfo, TypeRef)>[];
  final visible = ctx.visibleDeclarations[ctx.library];
  for (final c in candidates) {
    if (visible != null && !visible.containsKey(c.visibleName)) continue;
    final on = c.onType(ctx);
    if (type
        .copyWith(specifiedTypeArgs: const [])
        .isAssignableTo(ctx, on, forceAllowDynamic: false)) {
      applicable.add((c, on));
    }
  }
  if (applicable.isEmpty) return null;
  if (_hasOwnMember(ctx, type, name)) return null;
  // The extension whose receiver type is closest to the static type wins.
  final exact = applicable.firstWhereOrNull(
    (a) => a.$2 == type.copyWith(specifiedTypeArgs: const []),
  );
  return (exact ?? applicable.first).$1;
}

/// Compiles `target.name` as a call of an extension getter.
Variable compileExtensionGetterCall(
  CompilerContext ctx,
  ExtensionMemberInfo info,
  Variable target,
) {
  final receiver = target.boxIfNeeded(ctx);
  ctx.pushOp(PushArg.make(receiver.scopeFrameOffset), PushArg.LEN);
  return _emitCall(ctx, info);
}

/// Compiles `target.name(args)` as a call of an extension method.
Variable compileExtensionMethodCall(
  CompilerContext ctx,
  ExtensionMemberInfo info,
  Variable target,
  ArgumentList argumentList,
  AstNode source,
) {
  final receiver = target.boxIfNeeded(ctx);
  if (info.isBridge) {
    final def = info.bridgeDef!.methods[info.bridgeMember]!;
    compileArgumentListWithBridge(ctx, argumentList, def, before: [receiver]);
  } else {
    final dec = info.method!;
    compileArgumentList(
      ctx,
      argumentList,
      info.library,
      dec.parameters?.parameters ?? <FormalParameter>[],
      dec,
      before: [receiver],
      source: source,
    );
  }
  return _emitCall(ctx, info);
}

Variable _emitCall(CompilerContext ctx, ExtensionMemberInfo info) {
  TypeRef? returnType;
  if (info.isBridge) {
    final def = info.bridgeDef!;
    final fn =
        ctx.bridgeStaticFunctionIndices[info
            .library]!['#ext:${def.onType.spec!.name}.${info.memberKey}']!;
    ctx.pushOp(InvokeExternal.make(fn), InvokeExternal.LEN);
    final annotation = info.bridgeIsGetter
        ? def.getters[info.bridgeMember]!
        : def.methods[info.bridgeMember]!.returns;
    returnType = TypeRef.fromBridgeAnnotation(ctx, annotation);
  } else {
    final offset = DeferredOrOffset(file: info.library, name: info.functionKey);
    final loc = ctx.pushOp(Call.make(-1), Call.length);
    ctx.offsetTracker.setOffset(loc, offset);
    final ret = info.method!.returnType;
    returnType = ret == null
        ? null
        : TypeRef.fromAnnotation(ctx, info.library, ret);
  }
  ctx.pushOp(PushReturnValue.make(), PushReturnValue.LEN);
  final type = returnType ?? CoreTypes.dynamic.ref(ctx);
  // Interpreted functions return ints, doubles, bools and lists unboxed;
  // native bridge functions always return boxed values.
  return Variable.alloc(
    ctx,
    type.copyWith(
      boxed: info.isBridge || !type.isUnboxedAcrossFunctionBoundaries,
    ),
  );
}

/// Compiles every instance member of an extension declared in source into a
/// function whose first argument is the receiver (`this`).
void compileExtensionDeclaration(CompilerContext ctx, ExtensionDeclaration d) {
  final name = extensionNameOf(d);
  final onAnnotation = d.onClause?.extendedType;
  for (final m in d.body.members) {
    if (m is! MethodDeclaration || m.isStatic) continue;
    ctx.resetStack(position: 1);
    ctx.currentExtension = d;
    final onType = onAnnotation == null
        ? CoreTypes.object.ref(ctx)
        : TypeRef.fromAnnotation(
            ctx,
            ctx.library,
            onAnnotation,
          ).copyWith(specifiedTypeArgs: const [], nullable: false);
    compileExtensionMember(ctx, name, m, onType.copyWith(boxed: true));
    ctx.currentExtension = null;
  }
  ctx.resetStack();
}

/// Compiles one extension member like an instance method of the receiver.
void compileExtensionMember(
  CompilerContext ctx,
  String extensionName,
  MethodDeclaration d,
  TypeRef onType,
) {
  final b = d.body;
  final methodName = d.name.lexeme;
  final key =
      '$extensionName.${d.isGetter
          ? '$methodName*g'
          : d.isSetter
          ? '$methodName*s'
          : methodName}';
  final pos = beginMethod(ctx, d, d.offset, '$key()');

  ctx.beginAllocScope(existingAllocLen: (d.parameters?.parameters.length ?? 0));
  ctx.scopeFrameOffset += d.parameters?.parameters.length ?? 0;
  ctx.setLocal('#this', Variable(0, onType));
  final resolvedParams = d.parameters == null
      ? <PossiblyValuedParameter>[]
      : resolveFPLDefaults(ctx, d.parameters, true, allowUnboxed: false);

  if (b.isAsynchronous) {
    setupAsyncFunction(ctx);
  }

  var i = 1;
  for (final param in resolvedParams) {
    final p = param.parameter;
    var type = CoreTypes.dynamic.ref(ctx);
    if (p.type != null) {
      type = TypeRef.fromAnnotation(
        ctx,
        ctx.library,
        p.type!,
      ).copyWith(boxed: true);
    }
    ctx.setLocal(p.name!.lexeme, Variable(i, type));
    i++;
  }

  final expectedReturn = AlwaysReturnType.fromAnnotation(
    ctx,
    ctx.library,
    d.returnType,
    CoreTypes.dynamic.ref(ctx),
  );
  StatementInfo? stInfo;
  if (b is BlockFunctionBody) {
    stInfo = compileBlock(b.block, expectedReturn, ctx, name: '$methodName()');
  } else if (b is ExpressionFunctionBody) {
    ctx.beginAllocScope();
    final v = compileExpression(b.expression, ctx);
    stInfo = doReturn(ctx, expectedReturn, v, isAsync: b.isAsynchronous);
    ctx.endAllocScope();
  } else if (b is EmptyFunctionBody) {
    ctx.endAllocScope();
    return;
  } else {
    throw CompileError('Unknown function body type ${b.runtimeType}');
  }

  if (!(stInfo.willAlwaysReturn || stInfo.willAlwaysThrow)) {
    if (b.isAsynchronous) {
      asyncComplete(ctx, -1);
    } else {
      ctx.pushOp(Return.make(-1), Return.LEN);
    }
  }
  ctx.endAllocScope();

  ctx.topLevelDeclarationPositions[ctx.library]![key] = pos;
}

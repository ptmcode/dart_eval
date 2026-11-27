import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/src/eval/compiler/context.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';
import 'package:dart_eval/src/eval/runtime/ops/all_ops.dart';

class OffsetTracker {
  OffsetTracker(this.context);

  final Map<int, DeferredOrOffset> _deferredOffsets = {};
  CompilerContext context;

  void setOffset(int location, DeferredOrOffset offset) {
    _deferredOffsets[location] = offset;
  }

  /// The position of instance method [name] of [className], looked up along
  /// the class's superclasses when the class does not declare it itself.
  int _findInstanceMethod(int file, String className, String name) {
    int? file0 = file;
    String? cls = className;
    while (file0 != null && cls != null) {
      final own = context.instanceDeclarationPositions[file0]?[cls]?[2]?[name];
      if (own != null) return own as int;
      final decl = context.topLevelDeclarationsMap[file0]?[cls]?.declaration;
      final extendsClause = decl is ClassDeclaration
          ? decl.extendsClause
          : null;
      if (extendsClause == null) break;
      final superType =
          context.visibleTypes[file0]?[extendsClause.superclass.name.lexeme];
      file0 = superType?.file;
      cls = superType?.name;
    }
    throw StateError('Cannot find method $name of $className');
  }

  List<EvcOp> apply(List<EvcOp> source) {
    _deferredOffsets.forEach((pos, offset) {
      final op = source[pos];
      if (op is Call) {
        int resolvedOffset;

        // Just removing this for consistency for now
        /*if (offset.offset != null) {
          resolvedOffset = offset.offset!;
        } else*/
        if (offset.methodType == 2) {
          resolvedOffset = _findInstanceMethod(
            offset.file!,
            offset.className!,
            offset.name!,
          );
        } else {
          resolvedOffset = context
              .topLevelDeclarationPositions[offset.file!]![offset.name!]!;
        }
        final newOp = Call.make(resolvedOffset);
        source[pos] = newOp;
      } else if (op is PushObjectPropertyImpl) {
        final resolvedOffset =
            context.instanceGetterIndices[offset.file!]![offset
                .className!]![offset.name!]!;
        final newOp = PushObjectPropertyImpl.make(
          op.objectOffset,
          resolvedOffset,
        );
        source[pos] = newOp;
      }
    });
    return source;
  }
}

/// An structure pointing to a function that may or may not have been generated already. If it hasn't, the exact program
/// offset will be resolved later by the [OffsetTracker]
class DeferredOrOffset {
  DeferredOrOffset({
    this.offset,
    this.file,
    this.name,
    this.className,
    this.methodType,
    this.targetScopeFrameOffset,
  }) : assert(offset != null || name != null);

  final int? offset;
  final int? file;
  final String? className;
  final int? methodType;
  final String? name;
  final int? targetScopeFrameOffset;

  factory DeferredOrOffset.lookupStatic(
    CompilerContext ctx,
    int library,
    String parent,
    String name,
  ) {
    if (ctx.topLevelDeclarationPositions[library]?.containsKey(
          '$parent.$name',
        ) ??
        false) {
      return DeferredOrOffset(
        file: library,
        offset: ctx.topLevelDeclarationPositions[library]!['$parent.$name'],
        name: '$parent.$name',
      );
    } else {
      return DeferredOrOffset(file: library, name: '$parent.$name');
    }
  }

  @override
  String toString() {
    return 'DeferredOrOffset{offset: $offset, file: $file, name: $name}';
  }

  @override
  bool operator ==(Object other) =>
      other is DeferredOrOffset &&
      other.offset == offset &&
      other.file == file &&
      other.className == className &&
      other.name == name;

  @override
  int get hashCode =>
      offset.hashCode ^ className.hashCode ^ file.hashCode ^ name.hashCode;
}

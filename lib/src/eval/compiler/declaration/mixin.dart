import 'package:analyzer/dart/ast/ast.dart';
import 'package:dart_eval/src/eval/bridge/declaration.dart';
import 'package:dart_eval/src/eval/compiler/source.dart';

/// Looks a type name used in a `with` clause up in the scope of the class
/// that uses it.
typedef MixinLookup = DeclarationOrBridge? Function(NamedType type);

/// The instance members a class gets from its `with` clause, in the order the
/// compiler should add them to the class.
///
/// `mixin M {...}` declarations are turned into abstract classes when the
/// source is parsed (see `model/source.dart`), so a mixin is a
/// [ClassDeclaration] here. Members are copied into the using class and
/// compiled there, as if its author had written them in the class body.
/// A member of the class itself wins over a mixin member, a later mixin wins
/// over an earlier one, and a mixin wins over the superclass. Static members
/// are not inherited by `with`.
List<ClassMember> mixinMembersOf(
  ClassDeclaration cls,
  MixinLookup lookup, [
  Set<ClassDeclaration>? visiting,
]) {
  final withClause = cls.withClause;
  if (withClause == null) return const [];
  visiting ??= {};
  if (!visiting.add(cls)) return const [];

  final taken = <String>{for (final m in cls.body.members) ..._memberKeys(m)};
  final result = <ClassMember>[];
  // The last mixin has the highest priority.
  for (final type in withClause.mixinTypes.reversed) {
    final decl = lookup(type)?.declaration;
    if (decl is! ClassDeclaration) continue;
    final inherited = [
      ...decl.body.members,
      // A mixin composed of other mixins brings theirs along (lowest priority).
      ...mixinMembersOf(decl, lookup, visiting),
    ];
    for (final m in inherited) {
      if (m is ConstructorDeclaration) continue;
      if (m is FieldDeclaration && m.isStatic) continue;
      if (m is MethodDeclaration && m.isStatic) continue;
      final keys = _memberKeys(m);
      if (keys.any(taken.contains)) continue;
      taken.addAll(keys);
      result.add(m);
    }
  }
  visiting.remove(cls);
  return result;
}

Iterable<String> _memberKeys(ClassMember m) {
  if (m is MethodDeclaration) {
    final n = m.name.lexeme;
    return [m.isGetter ? '$n*g' : (m.isSetter ? '$n*s' : n)];
  }
  if (m is FieldDeclaration) {
    return [for (final v in m.fields.variables) v.name.lexeme];
  }
  return const [];
}

/// Resolves the type named in a `with` clause against the declarations
/// visible in the using library.
DeclarationOrBridge? resolveMixinType(
  Map<String, DeclarationOrPrefix> visible,
  NamedType type,
) {
  final prefix = type.importPrefix?.name.lexeme;
  final name = type.name.lexeme;
  if (prefix != null) {
    final scope = visible[prefix];
    return scope?.children?[name];
  }
  return visible[name]?.declaration;
}

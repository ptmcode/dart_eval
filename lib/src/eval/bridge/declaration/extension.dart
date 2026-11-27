import 'package:dart_eval/dart_eval_bridge.dart';

/// A bridged extension: getters and methods that appear to be declared on a
/// receiver type, but are implemented natively.
///
/// It is the bridge counterpart of Dart's `extension on T { ... }`, meant for
/// plugins that add members to existing types, such as GetX's `0.obs`,
/// `''.obs` and `<int>[].obs`.
///
/// Declare it at compile time with
/// [BridgeDeclarationRegistry.defineBridgeExtension], and register one
/// function per member at run time with `Runtime.registerBridgeFunc`, named
/// by [functionName] (the library is [library]). A member function is an
/// ordinary bridge function `(Runtime, $Value? target, List<$Value?> args)`
/// whose `args[0]` is the receiver; the arguments of a method follow it.
///
/// ```dart
/// // compile time
/// registry.defineBridgeExtension(
///   BridgeExtensionDef(
///     'package:get/get.dart',
///     BridgeTypeRef(CoreTypes.int),
///     getters: {'obs': BridgeTypeAnnotation(BridgeTypeRef(rxIntType))},
///   ),
/// );
/// // run time
/// runtime.registerBridgeFunc(
///   'package:get/get.dart',
///   BridgeExtensionDef.functionName(CoreTypes.int, 'obs', getter: true),
///   (rt, target, args) => $RxInt.wrap(RxInt(args[0]!.$value as int)),
/// );
/// ```
///
/// The extension applies to receivers whose static type is [onType] or a
/// subtype, in programs that import (or otherwise reach) [library]. A member
/// the receiver's own class declares wins over the extension's.
class BridgeExtensionDef extends BridgeDeclaration {
  const BridgeExtensionDef(
    this.library,
    this.onType, {
    this.getters = const {},
    this.methods = const {},
  });

  /// The library that declares this extension, such as
  /// `package:get/get.dart`.
  final String library;

  /// The receiver type. Its type arguments are ignored when matching.
  final BridgeTypeRef onType;

  /// Getters by name, with their type.
  final Map<String, BridgeTypeAnnotation> getters;

  /// Methods by name. The signature describes the arguments after the
  /// receiver.
  final Map<String, BridgeFunctionDef> methods;

  /// The name under which the native implementation of [member] on [onType]
  /// is registered with `Runtime.registerBridgeFunc`.
  static String functionName(
    BridgeTypeSpec onType,
    String member, {
    bool getter = false,
  }) => '#ext:${onType.name}.$member${getter ? '*g' : ''}';
}

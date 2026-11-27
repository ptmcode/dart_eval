import 'package:dart_eval/src/eval/compiler/context.dart';

class CompilerLabel {
  final int offset;
  final int Function(CompilerContext ctx) cleanup;
  final String? name;
  final LabelType type;

  /// Names (`outer: for (...)`) this label answers to for `break outer` and
  /// `continue outer`.
  final Set<String> names;

  /// Emits the code for a `continue` that targets this (loop) label.
  final void Function(CompilerContext ctx)? emitContinue;

  const CompilerLabel(
    this.type,
    this.offset,
    this.cleanup, {
    this.name,
    this.names = const {},
    this.emitContinue,
  });
}

class SimpleCompilerLabel implements CompilerLabel {
  @override
  get offset => -1;
  @override
  final String? name;
  @override
  get type => LabelType.block;
  @override
  Set<String> get names => const {};
  @override
  get emitContinue => null;

  const SimpleCompilerLabel({this.name});

  @override
  get cleanup => (CompilerContext ctx) {
    ctx.endAllocScopeQuiet();
    return -1;
  };
}

enum LabelType { loop, branch, block, switchCase }

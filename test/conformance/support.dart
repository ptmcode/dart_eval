import 'dart:async';
import 'dart:isolate';

import 'package:dart_eval/dart_eval.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:dart_eval/stdlib/core.dart';
import 'package:test/test.dart';

/// Converts interpreter values (`$int`, `$List`, ...) into plain Dart values,
/// recursively, so they can be compared with `equals`.
Object? normalize(Object? value) {
  if (value is $Future) {
    throw StateError('unexpected unawaited \$Future');
  }
  if (value is $Value) {
    return normalize(value.$reified);
  }
  if (value is List) return [for (final e in value) normalize(e)];
  if (value is Set) return {for (final e in value) normalize(e)};
  if (value is Map) {
    return {
      for (final e in value.entries) normalize(e.key): normalize(e.value),
    };
  }
  return value;
}

/// How a program is compiled and loaded.
enum Mode {
  /// `Compiler().compile` then `Runtime.ofProgram` (what an embedding host
  /// that compiles and runs in one process does).
  direct,

  /// `compileWriteAndLoad`: the program is serialized to bytecode and loaded
  /// back before it runs.
  bytecode,
}

/// A failure inside the isolate that ran a program (compile error, runtime
/// exception, ...). Carries only text so it can cross the isolate boundary.
class ConformanceFailure implements Exception {
  ConformanceFailure(this.message);
  final String message;

  @override
  String toString() => 'ConformanceFailure: $message';
}

/// Compiles and runs `main` in THIS isolate. Returns a plain Dart value, or a
/// [ConformanceFailure] if anything threw.
Future<Object?> runHere(String source, Mode mode) async {
  try {
    final packages = {
      'example': {'main.dart': source},
    };
    final Runtime runtime;
    if (mode == Mode.direct) {
      runtime = Runtime.ofProgram(Compiler().compile(packages));
    } else {
      runtime = Compiler().compileWriteAndLoad(packages);
    }
    var result = runtime.executeLib('package:example/main.dart', 'main');
    if (result is $Future) result = result.$value;
    if (result is Future) result = await result;
    return normalize(result);
  } catch (e) {
    // toString() of some interpreter errors recurses forever; guard it.
    String text;
    try {
      text = e.toString().split('\n').first;
    } catch (_) {
      text = '${e.runtimeType} (toString() overflowed the stack)';
    }
    return ConformanceFailure(text);
  }
}

/// Compiles a single-file program and runs its `main`, awaiting Future
/// results, and returns a plain Dart value.
///
/// Every program runs in a fresh isolate: the compiler/runtime keeps process
/// wide state, so programs compiled one after another in the same isolate
/// are not independent. A fresh isolate makes each case deterministic.
/// Throws [ConformanceFailure] when compiling or running fails.
Future<Object?> run(String source, {Mode mode = Mode.direct}) async {
  final result = await Isolate.run(() => runHere(source, mode));
  if (result is ConformanceFailure) throw result;
  return result;
}

/// Expected behaviour of one case in one [Mode].
sealed class Outcome {
  const Outcome();
}

/// Works and equals real Dart's [expected].
class Ok extends Outcome {
  const Ok(this.expected);
  final Object? expected;
}

/// Works: `main` throws, as in real Dart.
class Throws extends Outcome {
  const Throws();
}

/// Does NOT work: compiling or running throws.
class Gap extends Outcome {
  const Gap(this.reason);
  final String reason;
}

/// Returns a wrong value without throwing.
class Wrong extends Outcome {
  const Wrong({required this.dartResult, required this.actual});
  final Object? dartResult;
  final Object? actual;
}

/// Never terminates; kept skipped.
class Hang extends Outcome {
  const Hang();
}

void _register(String name, String source, Mode mode, Outcome outcome) {
  final label = '[${mode.name}] ';
  switch (outcome) {
    case Ok(:final expected):
      test('$label$name', () async {
        expect(await run(source, mode: mode), expected);
      });
    case Throws():
      test('$label$name', () async {
        await expectLater(run(source, mode: mode), throwsA(anything));
      });
    case Gap(:final reason):
      test('${label}GAP: $name', () async {
        Object? result;
        try {
          result = await run(source, mode: mode);
        } catch (_) {
          return; // still broken, as recorded. Reason: $reason
        }
        fail(
          'GAP CLOSED: "$name" now works in ${mode.name} mode '
          '(result: $result). Move it to supported() with its expected '
          'value. Recorded failure reason was: $reason',
        );
      });
    case Wrong(:final dartResult, :final actual):
      test('${label}WRONG: $name', () async {
        Object? result;
        try {
          result = await run(source, mode: mode);
        } catch (e) {
          fail(
            'CHANGED: "$name" now throws in ${mode.name} mode ($e). '
            'Reclassify as gap().',
          );
        }
        if (equals(dartResult).matches(result, {})) {
          fail(
            'FIXED: "$name" now returns the correct Dart result $dartResult '
            'in ${mode.name} mode. Move it to supported().',
          );
        }
        expect(
          result,
          actual,
          reason:
              'CHANGED: "$name" returns a different wrong value than '
              'recorded (real Dart: $dartResult).',
        );
      });
    case Hang():
      test('$label$name', () async {
        await run(source, mode: mode);
      }, skip: 'hangs: interpreter does not terminate');
  }
}

void _both(
  String name,
  String source,
  Outcome base,
  Outcome? direct,
  Outcome? bytecode,
) {
  _register(name, source, Mode.direct, direct ?? base);
  _register(name, source, Mode.bytecode, bytecode ?? base);
}

/// Works and matches real Dart. Both modes unless overridden with [direct] /
/// [bytecode] (e.g. `bytecode: Gap('...')`).
void supported(
  String name,
  String source,
  Object? expected, {
  Outcome? direct,
  Outcome? bytecode,
}) => _both(name, source, Ok(expected), direct, bytecode);

/// `main` throws, matching real Dart.
void supportedThrows(
  String name,
  String source, {
  Outcome? direct,
  Outcome? bytecode,
}) => _both(name, source, const Throws(), direct, bytecode);

/// Does NOT work today: compiling or running must throw. Fails with
/// "GAP CLOSED" the day it starts working so the list stays accurate.
void gap(
  String name,
  String source, {
  required String reason,
  Outcome? direct,
  Outcome? bytecode,
}) => _both(name, source, Gap(reason), direct, bytecode);

/// Returns a WRONG value without throwing. Records the wrong `actual`; fails
/// with "FIXED" when the result becomes correct.
void wrongResult(
  String name,
  String source, {
  required Object? dartResult,
  required Object? actual,
  Outcome? direct,
  Outcome? bytecode,
}) => _both(
  name,
  source,
  Wrong(dartResult: dartResult, actual: actual),
  direct,
  bytecode,
);

/// Never terminates in the interpreter today. Skipped so the suite finishes;
/// run it manually after an upgrade.
void hangs(String name, String source, {Outcome? direct, Outcome? bytecode}) =>
    _both(name, source, const Hang(), direct, bytecode);

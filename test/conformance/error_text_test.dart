import 'dart:isolate';

import 'package:dart_eval/dart_eval.dart';
import 'package:test/test.dart';

import 'support.dart';

/// Compiles and runs [source] in a fresh isolate. Returns:
/// - `NO ERROR` if running did not throw,
/// - `STACK OVERFLOW` if the thrown error's toString() overflowed the stack,
/// - `TEXT: <first line>` if toString() worked.
Future<String> _errorTextOutcome(String source, Mode mode) {
  return Isolate.run(() {
    final packages = {
      'example': {'main.dart': source},
    };
    Object error;
    try {
      final runtime = mode == Mode.direct
          ? Runtime.ofProgram(Compiler().compile(packages))
          : Compiler().compileWriteAndLoad(packages);
      runtime.executeLib('package:example/main.dart', 'main');
      return 'NO ERROR';
    } catch (e) {
      error = e;
    }
    try {
      return 'TEXT: ${error.toString().split('\n').first}';
    } on StackOverflowError {
      return 'STACK OVERFLOW';
    }
  });
}

/// Minimal known trigger: closures that capture a `for` loop variable, stored
/// in a typed list, with two of them called in one expression.
const _closureInLoop = r'''
List main() {
  var fs = <int Function()>[];
  for (var i = 0; i < 2; i++) {
    fs.add(() => i);
  }
  return [fs[0](), fs[1]()];
}
''';

void main() {
  // Closure frames refer to the frame they were created in, so printing the
  // runtime state of an error raised inside one used to recurse without end.
  for (final mode in Mode.values) {
    test('[${mode.name}] an error inside a closure in a loop has a readable '
        'toString', () async {
      final outcome = await _errorTextOutcome(_closureInLoop, mode);
      expect(outcome, startsWith('TEXT: dart_eval runtime exception'));
    });
  }

  for (final mode in Mode.values) {
    test('[${mode.name}] a plain runtime error has a readable toString', () {
      return _errorTextOutcome(r'''
        int main() { throw StateError('boom'); }
      ''', mode).then((o) => expect(o, startsWith('TEXT:')));
    });
  }

  for (final mode in Mode.values) {
    test('[${mode.name}] a compile error has a readable toString', () {
      return _errorTextOutcome(r'''
        class A { int get1() => 1; int run() { final f = get1; return f(); } }
        int main() => A().run();
      ''', mode).then((o) => expect(o, startsWith('TEXT:')));
    });
  }
}

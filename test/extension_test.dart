import 'package:dart_eval/dart_eval.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:test/test.dart';

dynamic run(Map<String, String> files, {String entry = 'main.dart'}) {
  final runtime = Runtime.ofProgram(Compiler().compile({'example': files}));
  final result = runtime.executeLib('package:example/$entry', 'main');
  return result is $Value ? result.$reified : result;
}

void main() {
  group('Extensions across files', () {
    test('an extension from an imported file applies', () {
      expect(
        run({
          'main.dart': '''
            import 'ext.dart';
            int main() => 5.triple + 'ab'.len2();
          ''',
          'ext.dart': '''
            extension IntX on int { int get triple => this * 3; }
            extension StrX on String { int len2() => length * 2; }
          ''',
        }),
        19,
      );
    });

    test('an extension in a file that is not imported does not apply', () {
      expect(
        () => run({
          'main.dart': '''
            import 'other.dart';
            int main() => other() + 5.triple;
          ''',
          'other.dart': 'int other() => 1;',
          'ext.dart': 'extension IntX on int { int get triple => this * 3; }',
        }),
        throwsA(anything),
      );
    });

    test('an extension helper function in the same file is reachable', () {
      expect(
        run({
          'main.dart': '''
            int helper(int v) => v + 100;
            extension IntX on int { int get viaHelper => helper(this); }
            int main() => 1.viaHelper;
          ''',
        }),
        101,
      );
    });

    test('`show` that leaves the extension out hides it, as in Dart', () {
      expect(
        () => run({
          'main.dart': '''
            import 'ext.dart' show helper;
            int main() => helper() + 2.triple;
          ''',
          'ext.dart': '''
            int helper() => 1;
            extension IntX on int { int get triple => this * 3; }
          ''',
        }),
        throwsA(anything),
      );
    });

    test('`show` that names the extension keeps it', () {
      expect(
        run({
          'main.dart': '''
            import 'ext.dart' show helper, IntX;
            int main() => helper() + 2.triple;
          ''',
          'ext.dart': '''
            int helper() => 1;
            extension IntX on int { int get triple => this * 3; }
          ''',
        }),
        7,
      );
    });
  });
}

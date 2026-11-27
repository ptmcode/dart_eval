import 'package:dart_eval/dart_eval.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:test/test.dart';

void main() {
  group('Function tests', () {
    late Compiler compiler;

    setUp(() {
      compiler = Compiler();
    });

    test('Simple tearoff', () {
      final runtime = compiler.compileWriteAndLoad({
        'example': {
          'main.dart': '''
            int main () {
              var fn = fun;
              return fn(4);
            }
            
            int fun(int a) {
              return a + 1;
            }
           ''',
        },
      });

      expect(runtime.executeLib('package:example/main.dart', 'main'), 5);
    });

    test('Tearoff as argument', () {
      final runtime = compiler.compileWriteAndLoad({
        'example': {
          'main.dart': '''
            int main () {
              return fun(4, fun2);
            }
            
            int fun(int a, Function fn) {
              return fn(a) + 1;
            }

            int fun2(int a) {
              return a + 2;
            }
           ''',
        },
      });

      expect(runtime.executeLib('package:example/main.dart', 'main'), 7);
    });

    test('Method tearoffs', () {
      final runtime = compiler.compileWriteAndLoad({
        'example': {
          'main.dart': '''
            int main () {
              return M(4).run();
            }
            
            class M {
              M(this.x);
              
              final int x;
              
              int run() {
                return load(x, add);
              }

              int load(int y, Function op) {
                return op(y) + 1;
              }

              int add(int y) {
                return y + 5;
              }
            }
            
          ''',
        },
      });

      expect(runtime.executeLib('package:example/main.dart', 'main'), 10);
    });

    // A method read through a receiver must stay bound to that receiver.
    group('Bound method tearoffs', () {
      int run(String body) {
        final runtime = compiler.compileWriteAndLoad({
          'example': {
            'main.dart':
                '''
            class A {
              A(this.n);
              int n;
              int get1() => n;
              int add(int y) => n + y;
              void bump() { n = n + 1; }
            }
            int apply(Function f) => f();
            class Holder {
              final A a = A(7);
              int viaField() { final f = a.get1; return f(); }
              int viaThis() { final f = this.viaField; return f(); }
            }
            $body
          ''',
          },
        });
        return runtime.executeLib('package:example/main.dart', 'main') as int;
      }

      test('stored in a local and called', () {
        expect(
          run('int main() { final a = A(4); final f = a.get1; return f(); }'),
          4,
        );
      });

      test('passed as an argument', () {
        expect(run('int main() { final a = A(4); return apply(a.get1); }'), 4);
      });

      test('with a positional argument', () {
        expect(
          run('int main() { final a = A(4); final f = a.add; return f(5); }'),
          9,
        );
      });

      test('through a field and through this', () {
        expect(
          run('int main() => Holder().viaField() + Holder().viaThis();'),
          14,
        );
      });

      test('each tear-off keeps its own receiver', () {
        expect(
          run(
            'int main() { final a = A(1); final b = A(10); final fa = a.get1; '
            'final fb = b.get1; return fa() * 100 + fb(); }',
          ),
          110,
        );
      });

      test('sees later changes to the receiver, and mutates it', () {
        expect(
          run(
            'int main() { final a = A(1); final get = a.get1; final bump = a.bump; '
            'bump(); bump(); return get() * 10 + a.n; }',
          ),
          33,
        );
      });

      test('called from host code without a receiver', () {
        final runtime = compiler.compileWriteAndLoad({
          'example': {
            'main.dart': '''
            class A { int n = 4; int get1() => n; }
            Function main() { final a = A(); return a.get1; }
          ''',
          },
        });
        final f =
            runtime.executeLib('package:example/main.dart', 'main')
                as EvalCallable;
        expect(f.call(runtime, null, [])!.$value, 4);
      });

      test('equal only for the same method on the same object', () {
        expect(
          run(
            'int main() { final a = A(1); final b = A(1); '
            'return (a.get1 == a.get1 ? 1 : 0) + (a.get1 == b.get1 ? 10 : 0) '
            '+ (a.get1 == a.bump ? 100 : 0); }',
          ),
          1,
        );
      });
    });
  });
}

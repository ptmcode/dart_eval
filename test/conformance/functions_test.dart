import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported('positional params', r'''
int add(int a, int b) => a + b;
int main() => add(2, 3);
''', 5);
  supported('optional positional param omitted', r'''
int f(int a, [int b = 10]) => a + b;
int main() => f(1);
''', 11);
  supported('optional positional param provided', r'''
int f(int a, [int b = 10]) => a + b;
int main() => f(1, 2);
''', 3);
  supported(
    'optional positional nullable no default',
    r'''
int f(int a, [int? b]) => a + (b ?? 100);
List main() => [f(1), f(1, 2)];
''',
    [101, 3],
  );
  supported(
    'multiple optional positional',
    r'''
int f([int a = 1, int b = 2, int c = 3]) => a * 100 + b * 10 + c;
List main() => [f(), f(9), f(9, 8), f(9, 8, 7)];
''',
    [123, 923, 983, 987],
  );
  supported(
    'named params',
    r'''
int f({int a = 1, int b = 2}) => a * 10 + b;
List main() => [f(), f(a: 5), f(b: 7), f(b: 7, a: 3)];
''',
    [12, 52, 17, 37],
  );
  supported(
    'named params nullable no default',
    r'''
String f({String? name}) => name ?? 'anon';
List main() => [f(), f(name: 'bob')];
''',
    ['anon', 'bob'],
  );
  supported('required named params', r'''
int f({required int a, required int b}) => a - b;
int main() => f(b: 1, a: 5);
''', 4);
  supported(
    'mixed positional and named',
    r'''
int f(int a, {int b = 2, required int c}) => a * 100 + b * 10 + c;
List main() => [f(1, c: 3), f(1, b: 5, c: 3)];
''',
    [123, 153],
  );
  supported('arrow function', r'''
int sq(int x) => x * x;
int main() => sq(7);
''', 49);
  supported(
    'block function with return',
    r'''
int f(int x) { if (x > 0) { return 1; } return 0; }
List main() => [f(5), f(-5)];
''',
    [1, 0],
  );
  supported('void function returns null implicitly', r'''
int counter = 0;
void bump() { counter++; }
int main() { bump(); bump(); return counter; }
''', 2);
  supported('function without return value used', r'''
Object? f() {}
Object? main() => f();
''', null);
  supported('recursion factorial', r'''
int fact(int n) => n <= 1 ? 1 : n * fact(n - 1);
int main() => fact(10);
''', 3628800);
  supported('recursion fibonacci', r'''
int fib(int n) { if (n < 2) return n; return fib(n - 1) + fib(n - 2); }
int main() => fib(15);
''', 610);
  supported(
    'mutual recursion',
    r'''
bool isEven(int n) => n == 0 ? true : isOdd(n - 1);
bool isOdd(int n) => n == 0 ? false : isEven(n - 1);
List main() => [isEven(10), isOdd(7), isEven(7)];
''',
    [true, true, false],
  );
  gap(
    'deep recursion',
    r'''
int sum(int n) => n == 0 ? 0 : n + sum(n - 1);
int main() => sum(1000);
''',
    reason:
        'dart_eval runtime exception: type \'int\' is not a subtype of type \'\$Value\' in type cast',
  );
  supported(
    'closure captures outer variable',
    r'''
int Function() make() { var c = 0; return () { c++; return c; }; }
List main() { var f = make(); f(); f(); return [f()]; }
''',
    [3],
  );
  supported('closure mutates outer variable', r'''
int main() { var total = 0; void add(int x) { total += x; } add(1); add(2); add(3); return total; }
''', 6);
  supported(
    'independent closure counters',
    r'''
int Function() make() { var c = 0; return () => ++c; }
List main() { var a = make(); var b = make(); a(); a(); return [a(), b()]; }
''',
    [3, 1],
  );
  supported('closure captures parameter', r'''
Function adder(int n) => (int x) => x + n;
int main() { var add5 = adder(5); return add5(10); }
''', 15);
  gap('closure over loop variable typed', r'''
List main() { var fs = <int Function()>[]; for (var i = 0; i < 3; i++) { var j = i; fs.add(() => j); } return [fs[0](), fs[1](), fs[2]()]; }
''', reason: 'RuntimeException (toString() overflowed the stack)');
  supported('higher order function takes function', r'''
int apply(int Function(int) f, int x) => f(x);
int main() => apply((n) => n * 3, 4);
''', 12);
  supported('higher order function returns function', r'''
int Function(int) mul(int k) => (x) => x * k;
int main() => mul(3)(5);
''', 15);
  supported('function typedef', r'''
typedef IntOp = int Function(int, int);
int run(IntOp op, int a, int b) => op(a, b);
int main() => run((a, b) => a - b, 9, 4);
''', 5);
  supported('typedef used as variable type', r'''
typedef Pred = bool Function(int);
bool main() { Pred p = (x) => x > 3; return p(5); }
''', true);
  supported('function stored in variable', r'''
int main() { var f = (int a) => a + 1; return f(1); }
''', 2);
  supported('function stored in list', r'''
int main() { var fs = <int Function(int)>[(a) => a + 1, (a) => a * 2]; return fs[1](fs[0](3)); }
''', 8);
  supported('function stored in map', r'''
int main() { var m = <String, int Function(int)>{'inc': (a) => a + 1}; return m['inc']!(1); }
''', 2);
  supported('anonymous function as argument', r'''
int main() { var l = [1, 2, 3]; return l.map((x) => x * 2).reduce((a, b) => a + b); }
''', 12);
  supported('anonymous function with block body', r'''
int main() { var l = [1, 2, 3]; var out = l.map((x) { var y = x * 2; return y + 1; }).toList(); return out[2]; }
''', 7);
  supported('immediately invoked function', r'''
int main() => ((int a) => a * 2)(4);
''', 8);
  supported('local function declaration', r'''
int main() { int twice(int x) => x * 2; return twice(5); }
''', 10);
  gap(
    'local function recursion',
    r'''
int main() { int f(int n) => n <= 0 ? 0 : n + f(n - 1); return f(4); }
''',
    reason:
        'CompileError: Could not find declaration "f" at "f" (file package:example/main.dart)',
  );
  supported('local function captures variable', r'''
int main() { var base = 10; int f(int x) => x + base; base = 20; return f(1); }
''', 21);
  supported(
    'generic function identity',
    r'''
T id<T>(T v) => v;
List main() => [id(1), id('a')];
''',
    [1, 'a'],
  );
  supported('generic function with explicit type arg', r'''
T id<T>(T v) => v;
int main() => id<int>(5);
''', 5);
  supported('generic function with list', r'''
T first<T>(List<T> l) => l.first;
int main() => first([4, 5]);
''', 4);
  supported('generic function with bound', r'''
T maxOf<T extends num>(T a, T b) => a > b ? a : b;
int main() => maxOf(3, 8);
''', 8);
  supported('tear-off top-level function', r'''
int inc(int x) => x + 1;
int main() { var f = inc; return f(1); }
''', 2);
  supported(
    'tear-off top-level passed to map',
    r'''
int inc(int x) => x + 1;
List main() => [1, 2].map(inc).toList();
''',
    [2, 3],
  );
  gap(
    'tear-off static method',
    r'''
class A { static int dbl(int x) => x * 2; }
int main() { var f = A.dbl; return f(4); }
''',
    reason:
        'CompileError: Cannot find file types for "A" at "A.dbl" (file package:example/main.dart)',
  );
  supported('tear-off instance method', r'''
class A { int v; A(this.v); int plus(int x) => v + x; }
int main() { var f = A(10).plus; return f(5); }
''', 15);
  supported(
    'tear-off instance method passed to map',
    r'''
class A { int k; A(this.k); int times(int x) => x * k; }
List main() => [1, 2, 3].map(A(3).times).toList();
''',
    [3, 6, 9],
  );
  gap(
    'tear-off constructor',
    r'''
class A { int v; A(this.v); }
int main() { var f = A.new; return f(3).v; }
''',
    reason:
        'CompileError: Cannot find file types for "A" at "A.new" (file package:example/main.dart)',
  );
  gap(
    'tear-off core method',
    r'''
List main() { var l = [3, 1, 2]; var f = l.add; f(9); return l; }
''',
    reason:
        'CompileError: Cannot call f as it is not a valid method at unknown (file package:example/main.dart)',
  );
  gap(
    'tear-off implicit this method called in same class',
    r'''
class A { int get1() => 1; int run() { final f = get1; return f(); } }
int main() => A().run();
''',
    reason:
        'CompileError: Unknown method A.f at "f()" (file package:example/main.dart)',
  );
  supported(
    'tear-off implicit this method passed as argument',
    r'''
class A { int dbl(int x) => x * 2; List run() => [1, 2].map(dbl).toList(); }
List main() => A().run();
''',
    [2, 4],
  );
  supported('method call on implicit this', r'''
class A { int a() => 1; int b() => a() + 1; }
int main() => A().b();
''', 2);
  supported('function returning function result chain', r'''
int Function() f() => () => 42;
int main() => f()();
''', 42);
  supported('function with default value expression', r'''
int f([int a = 2 * 3]) => a;
int main() => f();
''', 6);
  supported('named param default const', r'''
String f({String sep = ', '}) => sep;
String main() => f();
''', ', ');
  supported('optional param shadows', r'''
int f(int a, [int b = 0]) { b += a; return b; }
int main() => f(3);
''', 3);
  supported('call function with trailing comma args', r'''
int f(int a, int b) => a + b;
int main() => f(1, 2,);
''', 3);
  supported('function returning list literal', r'''
List<int> f() => [1, 2, 3];
int main() => f().length;
''', 3);
  supported('function returning map literal', r'''
Map<String, int> f() => {'a': 1};
int main() => f()['a']!;
''', 1);
  supported(
    'function param modification does not affect caller',
    r'''
int f(int a) { a = a + 1; return a; }
List main() { var x = 1; var y = f(x); return [x, y]; }
''',
    [1, 2],
  );
  // Used to throw at compile time (RangeError on an untyped list); it now
  // runs, but boxing a list argument copies it (BoxList), so the caller does
  // not see the callee's changes.
  supported('list param is shared reference', r'''
void f(List l) { l.add(1); }
int main() { var l = []; f(l); return l.length; }
''', 1);
  supported(
    'nullable function param',
    r'''
int f(int? a) => a ?? -1;
List main() => [f(null), f(3)];
''',
    [-1, 3],
  );
  supported(
    'function with dynamic param',
    r'''
String f(dynamic a) => a.toString();
List main() => [f(1), f('x'), f(null)];
''',
    ['1', 'x', 'null'],
  );
  supported('function type parameter call', r'''
int main() { int Function(int, int) f = (a, b) => a + b; return f(1, 2); }
''', 3);
  gap(
    'call method on function object',
    r'''
int f(int x) => x + 1;
int main() => Function.apply(f, [1]);
''',
    reason:
        'CompileError: Cannot find static method Function.apply at unknown (file package:example/main.dart)',
  );
  gap(
    'closure counter in class field',
    r'''
class C { int n = 0; Function get inc => () { n++; }; }
int main() { var c = C(); c.inc(); c.inc(); return c.n; }
''',
    reason:
        'CompileError: Unknown method C.inc at "c.inc()" (file package:example/main.dart)',
  );
  supported('function equality of tearoffs', r'''
int f(int x) => x;
bool main() => f == f;
''', true);
  gap(
    'callable class',
    r'''
class A { int call(int x) => x * 2; }
int main() => A()(4);
''',
    reason:
        'dart_eval runtime exception: type \'List<dynamic>\' is not a subtype of type \'int\' in type cast',
  );
  supported('callable class call method explicit', r'''
class A { int call(int x) => x * 2; }
int main() => A().call(4);
''', 8);
  supported('higher order fold with closure', r'''
int main() { var l = [1, 2, 3, 4]; var s = 0; l.forEach((x) { s += x; }); return s; }
''', 10);
  gap(
    'sync generator',
    r'''
Iterable<int> gen() sync* { yield 1; yield 2; yield 3; }
List main() => gen().toList();
''',
    reason:
        'CompileError: Unknown statement type YieldStatementImpl at unknown (file package:example/main.dart)',
  );
  gap(
    'async generator',
    r'''
Stream<int> gen() async* { yield 1; yield 2; }
Future main() async { var l = []; await for (var x in gen()) { l.add(x); } return l; }
''',
    reason:
        'CompileError: Unknown statement type YieldStatementImpl at unknown (file package:example/main.dart)',
  );
  gap(
    'yield star',
    r'''
Iterable<int> a() sync* { yield 1; yield* [2, 3]; }
List main() => a().toList();
''',
    reason:
        'CompileError: Unknown statement type YieldStatementImpl at unknown (file package:example/main.dart)',
  );
  supported('external typedef generic', r'''
typedef Conv<T, R> = R Function(T);
int main() { Conv<int, String> c = (x) => 'v$x'; return c(1).length; }
''', 2);
  supported('operator precedence in arrow body', r'''
int f(int a) => a + 1 * 2;
int main() => f(1);
''', 3);
  supported('closure returned from method', r'''
class A { int v = 3; int Function() getter() => () => v; }
int main() => A().getter()();
''', 3);
  supported('closure sees later mutation', r'''
int main() { var x = 1; var f = () => x; x = 5; return f(); }
''', 5);
  gap('recursive closure via variable', r'''
int main() { late int Function(int) f; f = (n) => n <= 1 ? 1 : n * f(n - 1); return f(5); }
''', reason: 'type \'int\' is not a subtype of type \'\$Value?\' in type cast');
  supported('many arguments', r'''
int f(int a, int b, int c, int d, int e, int g) => a + b + c + d + e + g;
int main() => f(1, 2, 3, 4, 5, 6);
''', 21);
  supported('named arguments order irrelevant', r'''
String f({required String a, required String b}) => a + b;
String main() => f(b: 'y', a: 'x');
''', 'xy');
  supported('positional param then optional named', r'''
int f(int a, {int b = 1}) => a + b;
int main() => f(1, b: 10);
''', 11);
}

import 'support.dart';

void main() {
  supported(
    'ternary on ints then arithmetic on the result',
    r'''
int f(int a, int b, bool c) { var r = c ? a * b : a - b; return r + a + b; } List main() => [f(5, 3, true), f(5, 3, false)];
''',
    [23, 10],
  );
  supported(
    'ternary mixing intrinsic and non intrinsic operands',
    r'''
int f(int a, int b, bool c) => c ? a + b : a * b; List main() => [f(5, 3, true), f(5, 3, false)];
''',
    [8, 15],
  );
  supported(
    'super positional params with ints strings doubles bools',
    r'''
class A { int i; String s; double d; bool b; A(this.i, this.s, this.d, this.b); } class B extends A { B(super.i, super.s, super.d, super.b); } List main() { var b = B(1, 'q', 1.5, true); return [b.i, b.s, b.d, b.b]; }
''',
    [1, 'q', 1.5, true],
  );
  supported(
    'super named params',
    r'''
class A { int x; String? n; A({required this.x, this.n}); } class B extends A { B({required super.x, super.n}); } List main() { var b = B(x: 4, n: 'z'); return [b.x, b.n]; }
''',
    [4, 'z'],
  );
  supported('super params mixed with own params', r'''
class A { int x; A(this.x); } class B extends A { int y; B(super.x, this.y); } int main() { var b = B(1, 2); return b.x * 10 + b.y; }
''', 12);
  supported('static field incremented by constructor', r'''
class A { static int count = 0; A() { count++; } } int main() { A(); A(); A(); return A.count; }
''', 3);
  supported(
    'static field without initializer starts null',
    r'''
class A { static int? v; static String? s; } List main() { var before = A.v; A.v = 3; A.s = 'x'; return [before, A.v, A.s]; }
''',
    [null, 3, 'x'],
  );
  supported(
    'static field assigned inside static method',
    r'''
class A { static int n = 10; static int inc() => ++n; static void reset() { n = 0; } } List main() { A.inc(); var a = A.inc(); A.reset(); return [a, A.n]; }
''',
    [12, 0],
  );
  supported('static field read in instance method', r'''
class A { static int base = 100; int v; A(this.v); int total() => base + v; } int main() => A(5).total();
''', 105);
  supported('static field compound assignment', r'''
class A { static int n = 1; static void f() { n += 4; n *= 2; } } int main() { A.f(); return A.n; }
''', 10);
  supported('factory singleton with null aware assignment', r'''
class A { static A? _i; int n = 0; A._(); factory A() => _i ??= A._(); } int main() { A().n++; A().n++; return A().n; }
''', 2);
  supported(
    'null aware assignment evaluates right side once and only when null',
    r'''
dynamic main() { int? z; var calls = 0; int f() { calls++; return 1; } z ??= f(); z ??= f(); int? w = 5; w ??= f(); return [z, calls, w]; }
''',
    [1, 1, 5],
  );
  supported(
    'null aware assignment value',
    r'''
dynamic main() { int? a; var b = (a ??= 4); var c = (a ??= 9); return [a, b, c]; }
''',
    [4, 4, 4],
  );
  supported(
    'null aware assignment on map entry and list element',
    r'''
dynamic main() { var m = <String, int>{}; m['a'] ??= 3; m['a'] ??= 5; var l = <int?>[null, 2]; l[0] ??= 7; l[1] ??= 8; return [m, l]; }
''',
    [
      {'a': 3},
      [7, 2],
    ],
  );
  supported(
    'top level variable without initializer',
    r'''
int? g; late int h; dynamic main() { var a = g; g = 5; h = 6; g ??= 9; return [a, g, h]; }
''',
    [null, 5, 6],
  );
  supported(
    'inherited method called through subclass without constructor',
    r'''
class A { int f() => 1; int g() => f() + 1; } class B extends A {} class C extends B { int h() => g() + 1; } List main() => [B().f(), C().g(), C().h()];
''',
    [1, 2, 3],
  );
  supported('abstract class with concrete method and subclass', r'''
abstract class A { int v(); int twice() => v() * 2; } class B extends A { int v() => 4; } int main() => B().twice();
''', 8);
  supported(
    'enum method with ternary on ints',
    r'''
enum Op { add, sub; int apply(int a, int b) => this == Op.add ? a + b : a - b; } List main() => [Op.add.apply(5, 3), Op.sub.apply(5, 3)];
''',
    [8, 2],
  );
}

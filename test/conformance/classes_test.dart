import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported('default constructor', r'''
class A { int x = 5; }
int main() => A().x;
''', 5);
  supported('constructor with this params', r'''
class A { int x; int y; A(this.x, this.y); }
int main() { var a = A(1, 2); return a.x * 10 + a.y; }
''', 12);
  supported(
    'constructor with optional this params',
    r'''
class A { int x; int y; A(this.x, [this.y = 7]); }
List main() => [A(1).y, A(1, 2).y];
''',
    [7, 2],
  );
  supported(
    'constructor with named this params',
    r'''
class A { int x; int y; A({required this.x, this.y = 9}); }
List main() { var a = A(x: 1); return [a.x, a.y]; }
''',
    [1, 9],
  );
  supported(
    'named constructor',
    r'''
class A { int x; A(this.x); A.zero() : x = 0; A.of(int v) : x = v * 2; }
List main() => [A.zero().x, A.of(4).x];
''',
    [0, 8],
  );
  supported('factory constructor', r'''
class A { int x; A._(this.x); factory A(int v) => A._(v + 1); }
int main() => A(1).x;
''', 2);
  supported('factory returns cached instance', r'''
class A { static A? _i; int n = 0; A._(); factory A() => _i ??= A._(); }
int main() { A().n++; A().n++; return A().n; }
''', 2);
  supported('const constructor', r'''
class A { final int x; const A(this.x); }
int main() { const a = A(3); return a.x; }
''', 3);
  // Was a gap (identical() threw on interpreted objects). It now runs, but
  // `const` instances are not canonicalized, so the answer is still wrong.
  wrongResult(
    'const constructor identical canonicalization',
    r'''
class A { final int x; const A(this.x); }
bool main() => identical(const A(1), const A(1));
''',
    dartResult: true,
    actual: false,
  );
  supported('initializer list', r'''
class A { int x; int y; A(int v) : x = v, y = v * 2; }
int main() { var a = A(3); return a.x + a.y; }
''', 9);
  supported('initializer list with assert', r'''
class A { int x; A(int v) : assert(v > 0), x = v; }
int main() => A(2).x;
''', 2);
  supported('constructor body runs after initializers', r'''
class A { int x; int y = 0; A(this.x) { y = x + 1; } }
int main() => A(1).y;
''', 2);
  supported('redirecting constructor', r'''
class A { int x; A(this.x); A.two() : this(2); }
int main() => A.two().x;
''', 2);
  supported('field initializers', r'''
class A { int x = 1; int y = 2; int z = 3; }
int main() { var a = A(); return a.x + a.y + a.z; }
''', 6);
  supported('field initializer uses other constructor param', r'''
class A { int x; String s; A(this.x) : s = 'v$x'; }
String main() => A(5).s;
''', 'v5');
  supported('inheritance field and method', r'''
class A { int x = 1; int get2() => 2; }
class B extends A { int y = 3; }
int main() { var b = B(); return b.x + b.y + b.get2(); }
''', 6);
  supported('super constructor call', r'''
class A { int x; A(this.x); }
class B extends A { B() : super(10); }
int main() => B().x;
''', 10);
  supported('super parameters', r'''
class A { int x; A(this.x); }
class B extends A { int y; B(super.x, this.y); }
int main() { var b = B(1, 2); return b.x * 10 + b.y; }
''', 12);
  supported('super named parameters', r'''
class A { int x; A({required this.x}); }
class B extends A { B({required super.x}); }
int main() => B(x: 4).x;
''', 4);
  supported('super method call', r'''
class A { String hi() => 'A'; }
class B extends A { String hi() => super.hi() + 'B'; }
String main() => B().hi();
''', 'AB');
  supported('override method', r'''
class A { int v() => 1; }
class B extends A { int v() => 2; }
int main() { A a = B(); return a.v(); }
''', 2);
  supported('polymorphism over list', r'''
class S { int area() => 0; }
class Sq extends S { int side; Sq(this.side); int area() => side * side; }
class Rc extends S { int w; int h; Rc(this.w, this.h); int area() => w * h; }
int main() { var l = <S>[Sq(2), Rc(2, 3), S()]; var t = 0; for (var s in l) { t += s.area(); } return t; }
''', 10);
  supported('multi-level inheritance', r'''
class A { int a() => 1; }
class B extends A { int b() => a() + 1; }
class C extends B { int c() => b() + 1; }
int main() => C().c();
''', 3);
  supported('abstract class with concrete subclass', r'''
abstract class A { int v(); int twice() => v() * 2; }
class B extends A { int v() => 4; }
int main() => B().twice();
''', 8);
  supported('abstract class cannot be instantiated check via subclass', r'''
abstract class A { int v(); }
class B extends A { int v() => 1; }
bool main() { A a = B(); return a is A; }
''', true);
  supported('implements interface', r'''
abstract class I { int v(); }
class B implements I { int v() => 9; }
int main() { I i = B(); return i.v(); }
''', 9);
  supported('implements multiple interfaces', r'''
abstract class I { int a(); }
abstract class J { int b(); }
class K implements I, J { int a() => 1; int b() => 2; }
int main() { var k = K(); return k.a() + k.b(); }
''', 3);
  supported(
    'is check on class hierarchy',
    r'''
class A {}
class B extends A {}
List main() { Object o = B(); return [o is A, o is B, A() is B]; }
''',
    [true, true, false],
  );
  supported('static field', r'''
class A { static int count = 0; A() { count++; } }
int main() { A(); A(); A(); return A.count; }
''', 3);
  supported('static const', r'''
class A { static const int k = 5; }
int main() => A.k;
''', 5);
  supported('static method', r'''
class A { static int add(int a, int b) => a + b; }
int main() => A.add(1, 2);
''', 3);
  supported('static method uses static field', r'''
class A { static int n = 10; static int inc() => ++n; }
int main() { A.inc(); return A.inc(); }
''', 12);
  supported('getter', r'''
class A { int _v = 3; int get v => _v; }
int main() => A().v;
''', 3);
  supported('computed getter', r'''
class R { int w; int h; R(this.w, this.h); int get area => w * h; }
int main() => R(2, 5).area;
''', 10);
  supported('setter', r'''
class A { int _v = 0; set v(int x) { _v = x * 2; } int get v => _v; }
int main() { var a = A(); a.v = 5; return a.v; }
''', 10);
  supported(
    'setter validation',
    r'''
class A { int _v = 0; set v(int x) { if (x > 0) _v = x; } int get v => _v; }
List main() { var a = A(); a.v = -1; var r1 = a.v; a.v = 4; return [r1, a.v]; }
''',
    [0, 4],
  );
  supported('static getter', r'''
class A { static int get k => 77; }
int main() => A.k;
''', 77);
  supported('private fields and methods', r'''
class A { int _x = 1; int _m() => _x + 1; int pub() => _m(); }
int main() => A().pub();
''', 2);
  supported('private constructor', r'''
class A { int x; A._(this.x); static A make() => A._(5); }
int main() => A.make().x;
''', 5);
  supported(
    'operator ==',
    r'''
class P { int x; P(this.x); bool operator ==(Object other) => other is P && other.x == x; int get hashCode => x; }
List main() => [P(1) == P(1), P(1) == P(2), P(1) != P(2)];
''',
    [true, false, true],
  );
  supported('operator +', r'''
class V { int x; V(this.x); V operator +(V o) => V(x + o.x); }
int main() => (V(1) + V(2)).x;
''', 3);
  supported(
    'operator minus and unary minus',
    r'''
class V { int x; V(this.x); V operator -(V o) => V(x - o.x); V operator -() => V(-x); }
List main() => [(V(5) - V(2)).x, (-V(3)).x];
''',
    [3, -3],
  );
  supported('operator index', r'''
class M { List d = [10, 20, 30]; int operator [](int i) => d[i]; }
int main() => M()[1];
''', 20);
  supported('operator index assign', r'''
class M { List d = [0, 0]; int operator [](int i) => d[i]; void operator []=(int i, int v) { d[i] = v; } }
int main() { var m = M(); m[1] = 9; return m[1]; }
''', 9);
  supported(
    'operator comparison',
    r'''
class V { int x; V(this.x); bool operator <(V o) => x < o.x; bool operator >(V o) => x > o.x; }
List main() => [V(1) < V(2), V(1) > V(2)];
''',
    [true, false],
  );
  supported('operator multiply', r'''
class V { int x; V(this.x); V operator *(int k) => V(x * k); }
int main() => (V(3) * 4).x;
''', 12);
  supported('toString override used in interpolation', r'''
class A { String toString() => 'A!'; }
String main() => 'x ${A()} y';
''', 'x A! y');
  supported('toString override direct', r'''
class A { String toString() => 'custom'; }
String main() => A().toString();
''', 'custom');
  supported('toString override with fields', r'''
class P { int x; int y; P(this.x, this.y); String toString() => 'P($x, $y)'; }
String main() => '${P(1, 2)}';
''', 'P(1, 2)');
  supported('toString in list join', r'''
class A { int n; A(this.n); String toString() => 'a$n'; }
String main() => [A(1), A(2)].join(',');
''', 'a1,a2');
  supported('default toString', r'''
class A {}
bool main() => A().toString().contains('A');
''', true);
  wrongResult(
    'hashCode override used in set',
    r'''
class P { int x; P(this.x); bool operator ==(Object o) => o is P && o.x == x; int get hashCode => x.hashCode; }
int main() { var s = {P(1), P(1), P(2)}; return s.length; }
''',
    dartResult: 2,
    actual: 3,
  );
  supported('mixin applied with with', r'''
mixin M { int hi() => 5; }
class A with M {}
int main() => A().hi();
''', 5);
  supported('mixin with state', r'''
mixin Counter { int c = 0; void inc() { c++; } }
class A with Counter {}
int main() { var a = A(); a.inc(); a.inc(); return a.c; }
''', 2);
  supported('mixin on superclass', r'''
class Base { int v() => 1; }
mixin M on Base { int w() => v() + 1; }
class D extends Base with M {}
int main() => D().w();
''', 2);
  supported('multiple mixins', r'''
mixin A { int a() => 1; }
mixin B { int b() => 2; }
class C with A, B {}
int main() { var c = C(); return c.a() + c.b(); }
''', 3);
  supported('mixin is check', r'''
mixin M {}
class A with M {}
bool main() => A() is M;
''', true);
  supported('extension method on int', r'''
extension IntX on int { int doubled() => this * 2; }
int main() => 4.doubled();
''', 8);
  supported('extension getter on int', r'''
extension IntX on int { int get squared => this * this; }
int main() => 5.squared;
''', 25);
  supported('extension method on String', r'''
extension StrX on String { String shout() => toUpperCase() + '!'; }
String main() => 'hi'.shout();
''', 'HI!');
  supported(
    'extension getter on String',
    r'''
extension StrX on String { bool get isHello => this == 'hello'; }
List main() => ['hello'.isHello, 'x'.isHello];
''',
    [true, false],
  );
  supported('extension method on user class', r'''
class A { int v = 2; }
extension AX on A { int plus(int k) => v + k; }
int main() => A().plus(3);
''', 5);
  supported('extension getter on user class', r'''
class A { int v = 2; }
extension AX on A { int get doubled => v * 2; }
int main() => A().doubled;
''', 4);
  supported('extension on List', r'''
extension LX on List<int> { int get total { var s = 0; for (var e in this) { s += e; } return s; } }
int main() => [1, 2, 3].total;
''', 6);
  gap('extension with operator', r'''
class A { int v; A(this.v); }
extension AX on A { A operator +(A o) => A(v + o.v); }
int main() => (A(1) + A(2)).v;
''', reason: 'CompileError: Unsupported! at unknown');
  supported('unnamed extension', r'''
extension on int { int get half => this ~/ 2; }
int main() => 10.half;
''', 5);
  supported('generic class', r'''
class Box<T> { T v; Box(this.v); T get() => v; }
int main() => Box<int>(5).get();
''', 5);
  supported('generic class inferred', r'''
class Box<T> { T v; Box(this.v); }
String main() => Box('s').v;
''', 's');
  supported('generic class with list', r'''
class Stack<T> { List<T> items = []; void push(T v) { items.add(v); } T pop() => items.removeLast(); int get size => items.length; }
int main() { var s = Stack<int>(); s.push(1); s.push(2); s.pop(); return s.size; }
''', 1);
  supported('generic class two params', r'''
class Pair<A, B> { A a; B b; Pair(this.a, this.b); }
String main() { var p = Pair<int, String>(1, 'x'); return '${p.a}${p.b}'; }
''', '1x');
  supported('generic class with bound', r'''
class N<T extends num> { T v; N(this.v); double half() => v / 2; }
double main() => N(5).half();
''', 2.5);
  supported('generic method in class', r'''
class A { T id<T>(T v) => v; }
int main() => A().id<int>(4);
''', 4);
  supported('generic abstract class implemented', r'''
abstract class Repo<T> { T get(); }
class IntRepo implements Repo<int> { int get() => 3; }
int main() => IntRepo().get();
''', 3);
  supported('enum simple', r'''
enum Color { red, green, blue }
String main() => Color.green.name;
''', 'green');
  supported(
    'enum index',
    r'''
enum Color { red, green, blue }
List main() => [Color.red.index, Color.blue.index];
''',
    [0, 2],
  );
  supported(
    'enum values',
    r'''
enum Color { red, green, blue }
List main() => Color.values.map((c) => c.name).toList();
''',
    ['red', 'green', 'blue'],
  );
  supported('enum values length', r'''
enum Color { red, green, blue }
int main() => Color.values.length;
''', 3);
  supported(
    'enum equality',
    r'''
enum Color { red, green }
List main() => [Color.red == Color.red, Color.red == Color.green, identical(Color.green, Color.green)];
''',
    [true, false, true],
  );
  supported('enum with fields', r'''
enum Planet { a(1, 'x'), b(2, 'y'); final int n; final String s; const Planet(this.n, this.s); }
String main() => '${Planet.b.n}${Planet.b.s}';
''', '2y');
  supported(
    'enum with methods',
    r'''
enum Op { add, sub; int apply(int a, int b) => this == Op.add ? a + b : a - b; }
List main() => [Op.add.apply(5, 3), Op.sub.apply(5, 3)];
''',
    [8, 2],
  );
  supported('enum with getter', r'''
enum Size { s(1), l(3); final int v; const Size(this.v); int get doubled => v * 2; }
int main() => Size.l.doubled;
''', 6);
  supported(
    'enum switch statement',
    r'''
enum Color { red, green, blue }
int f(Color c) { switch (c) { case Color.red: return 1; case Color.green: return 2; case Color.blue: return 3; } }
List main() => [f(Color.red), f(Color.blue)];
''',
    [1, 3],
  );
  supported('enum in map key', r'''
enum K { a, b }
int main() { var m = {K.a: 1, K.b: 2}; return m[K.b]!; }
''', 2);
  supported('enum in list contains', r'''
enum K { a, b, c }
bool main() => [K.a, K.b].contains(K.b);
''', true);
  supported('enum toString', r'''
enum K { a }
String main() => K.a.toString();
''', 'K.a');
  gap(
    'enum valueOf via byName',
    r'''
enum K { a, b }
String main() => K.values.byName('b').name;
''',
    reason:
        'CompileError: Cannot resolve type of "K.values" on "K" at "K.values" (file package:example/main.dart)',
  );
  supported('enum implements interface', r'''
abstract class Named { String label(); }
enum E implements Named { x; String label() => 'E.x'; }
String main() => E.x.label();
''', 'E.x');
  supported('enum static const', r'''
enum E { a, b; static const E def = E.b; }
String main() => E.def.name;
''', 'b');
  supported('sealed class with subclasses', r'''
sealed class S {}
class A extends S { int x = 1; }
class B extends S { int y = 2; }
int main() { S s = B(); if (s is A) { return s.x; } else if (s is B) { return s.y; } return 0; }
''', 2);
  supported('sealed class exhaustive switch statement', r'''
sealed class S {}
class A extends S {}
class B extends S {}
int f(S s) { switch (s) { case A(): return 1; case B(): return 2; } }
int main() => f(B());
''', 2);
  supported('sealed class switch expression', r'''
sealed class S {}
class A extends S {}
class B extends S {}
int main() { S s = A(); return switch (s) { A() => 1, B() => 2 }; }
''', 1);
  supported('class with list field mutation', r'''
class A { List<int> l = []; void add(int v) => l.add(v); }
int main() { var a = A(); a.add(1); a.add(2); return a.l.length; }
''', 2);
  supported(
    'instance fields independent',
    r'''
class A { int v = 0; }
List main() { var a = A(); var b = A(); a.v = 5; return [a.v, b.v]; }
''',
    [5, 0],
  );
  supported(
    'object identity',
    r'''
class A {}
List main() { var a = A(); var b = A(); return [a == b, a == a, identical(a, b)]; }
''',
    [false, true, false],
  );
  supported('this reference returns self', r'''
class A { int v = 1; A me() => this; }
int main() { var a = A(); return a.me().v; }
''', 1);
  supported('method chaining via this', r'''
class B { int n = 0; B add(int k) { n += k; return this; } }
int main() => (B()..n = 0).add(1).add(2).n;
''', 3);
  supported('class field of other class type', r'''
class E { int v = 4; }
class A { E e = E(); }
int main() => A().e.v;
''', 4);
  supported(
    'null field access',
    r'''
class A { String? s; }
List main() { var a = A(); return [a.s, a.s?.length]; }
''',
    [null, null],
  );
  supported('interface with getter', r'''
abstract class I { int get v; }
class A implements I { int get v => 8; }
int main() { I i = A(); return i.v; }
''', 8);
  gap(
    'class extends core Object explicitly',
    r'''
class A extends Object { int x = 1; }
int main() => A().x;
''',
    reason:
        'CompileError: Bridge class Object is a wrapper, not a bridge, so you can\'t extend it at unknown (file package:example/main.dart)',
  );
  supported('exception subclass', r'''
class MyErr implements Exception { String m; MyErr(this.m); String toString() => 'MyErr: $m'; }
String main() { try { throw MyErr('x'); } catch (e) { return e.toString(); } }
''', 'MyErr: x');
  gap(
    'extends core class List',
    r'''
class L extends Iterable<int> { Iterator<int> get iterator => [1, 2].iterator; }
int main() => L().length;
''',
    reason:
        'CompileError: Bridge class Iterable<int> is a wrapper, not a bridge, so you can\'t extend it at unknown (file package:example/main.dart)',
  );
  supported('class with const list field', r'''
class A { final List<int> l = const [1, 2]; }
int main() => A().l.length;
''', 2);
  supported('static member via instance not allowed means class call', r'''
class A { static String name() => 'A'; String hi() => name(); }
String main() => A().hi();
''', 'A');
  supported('abstract getter implemented', r'''
abstract class A { int get v; }
class B extends A { int get v => 2; }
int main() => B().v;
''', 2);
  supported('inheritance getter override', r'''
class A { int get v => 1; }
class B extends A { int get v => 2; }
int main() { A a = B(); return a.v; }
''', 2);
  supported(
    'inheritance with field initializers order',
    r'''
class A { int x = 1; }
class B extends A { int y = 2; }
List main() { var b = B(); return [b.x, b.y]; }
''',
    [1, 2],
  );
  supported('super toString', r'''
class A { String toString() => 'A'; }
class B extends A { String toString() => 'B>${super.toString()}'; }
String main() => B().toString();
''', 'B>A');
  supported('constructor with required positional and default object', r'''
class A { int x; String n; A(this.x, [this.n = 'z']); }
String main() => A(1).n;
''', 'z');
  supported('call super method not overridden', r'''
class A { int f() => 1; }
class B extends A {}
int main() => B().f();
''', 1);
  supported('instance method uses field via this', r'''
class A { int v = 3; int get() => this.v; }
int main() => A().get();
''', 3);
  supported('field shadowed by parameter', r'''
class A { int v; A(int v) : v = v + 1; }
int main() => A(1).v;
''', 2);
  supported('final field cannot be reassigned but read', r'''
class A { final int v; A(this.v); }
int main() => A(9).v;
''', 9);
  supported('late final field with initializer', r'''
class A { late final int v = 5; }
int main() => A().v;
''', 5);
  supported('inheritance field and method with explicit constructors', r'''
class A { int x = 1; A(); int get2() => 2; }
class B extends A { int y = 3; B(); }
int main() { var b = B(); return b.x + b.y + b.get2(); }
''', 6);
  supported('super method call with explicit constructors', r'''
class A { A(); String hi() => 'A'; }
class B extends A { B(); String hi() => super.hi() + 'B'; }
String main() => B().hi();
''', 'AB');
  supported('override method with explicit constructors', r'''
class A { A(); int v() => 1; }
class B extends A { B(); int v() => 2; }
int main() { A a = B(); return a.v(); }
''', 2);
  supported('polymorphism over list with explicit constructors', r'''
class S { S(); int area() => 0; }
class Sq extends S { int side; Sq(this.side); int area() => side * side; }
class Rc extends S { int w; int h; Rc(this.w, this.h); int area() => w * h; }
int main() { var l = <S>[Sq(2), Rc(2, 3), S()]; var t = 0; for (var s in l) { t += s.area(); } return t; }
''', 10);
  supported('multi-level inheritance with explicit constructors', r'''
class A { A(); int a() => 1; }
class B extends A { B(); int b() => a() + 1; }
class C extends B { C(); int c() => b() + 1; }
int main() => C().c();
''', 3);
  supported('abstract class with concrete subclass explicit constructors', r'''
abstract class A { A(); int v(); int twice() => v() * 2; }
class B extends A { B(); int v() => 4; }
int main() => B().twice();
''', 8);
  supported(
    'is check on class hierarchy with explicit constructors',
    r'''
class A { A(); }
class B extends A { B(); }
List main() { Object o = B(); return [o is A, o is B, A() is B]; }
''',
    [true, true, false],
  );
  supported('super toString with explicit constructors', r'''
class A { A(); String toString() => 'A'; }
class B extends A { B(); String toString() => 'B>' + super.toString(); }
String main() => B().toString();
''', 'B>A');
  supported('inheritance getter override with explicit constructors', r'''
class A { A(); int get v => 1; }
class B extends A { B(); int get v => 2; }
int main() { A a = B(); return a.v; }
''', 2);
  supported('abstract getter implemented with explicit constructors', r'''
abstract class A { A(); int get v; }
class B extends A { B(); int get v => 2; }
int main() => B().v;
''', 2);
  supported('static field qualified access', r'''
class A { static int count = 0; A(); }
int main() { A.count++; A.count++; return A.count; }
''', 2);
  supported('static field read in static method', r'''
class A { static int n = 10; static int get() => A.n; }
int main() => A.get();
''', 10);
  supported('static field mutated from constructor via class name', r'''
class A { static int count = 0; A() { A.count++; } }
int main() { A(); A(); A(); return A.count; }
''', 3);
  supported('static const via class name expression', r'''
class A { static const int k = 5; static const int j = k + 1; }
int main() => A.j;
''', 6);
  supported('top level getter', r'''
int get five => 5;
int main() => five;
''', 5);
  gap(
    'top level setter',
    r'''
int _v = 0;
set v(int x) { _v = x; }
int main() { v = 4; return _v; }
''',
    reason:
        'CompileError: Cannot find value to set: v at unknown (file package:example/main.dart)',
  );
  supported('toString override direct with explicit ctor', r'''
class A { A(); String toString() => 'custom'; }
String main() => A().toString();
''', 'custom');
  supported('toString override interpolation with explicit ctor', r'''
class A { A(); String toString() => 'A!'; }
String main() => 'x ${A()} y';
''', 'x A! y');
  supported('field access operator plus uses other instance', r'''
class V { int x; V(this.x); int sum(V o) => x + o.x; }
int main() => V(1).sum(V(2));
''', 3);
  supported('operator plus with typed other', r'''
class V { int x; V(this.x); V operator +(V o) { return V(this.x + o.x); } }
int main() { var v = V(1) + V(2); return v.x; }
''', 3);
  supported('operator index with typed field', r'''
class M { List<int> d = [10, 20, 30]; M(); int operator [](int i) { return d[i]; } }
int main() { var m = M(); return m[1]; }
''', 20);
  supported(
    'operator equals on two instances without hashCode',
    r'''
class P { int x; P(this.x); bool operator ==(Object other) => other is P && other.x == x; }
List main() => [P(1) == P(1), P(1) == P(2)];
''',
    [true, false],
  );
  supported('enum name via index lookup', r'''
enum Color { red, green, blue }
int main() => Color.green.index;
''', 1);
  supported('enum identity compare', r'''
enum Color { red, green }
bool main() { var c = Color.red; return c == Color.red; }
''', true);
  supported('enum switch via index', r'''
enum Color { red, green, blue }
int main() { switch (Color.blue) { case Color.blue: return 3; default: return 0; } }
''', 3);
  supported('enum passed to function', r'''
enum Color { red, green }
int f(Color c) { if (c == Color.red) return 1; return 2; }
int main() => f(Color.green);
''', 2);
  supported('enum as field', r'''
enum Color { red, green }
class A { Color c; A(this.c); }
int main() => A(Color.green).c.index;
''', 1);
  supported('mixin declared but class without with', r'''
mixin M { int hi() => 5; }
class A { A(); }
int main() => A() is M ? 1 : 0;
''', 0);
  supported('interface class used as type only', r'''
abstract class I { int v(); }
class A implements I { A(); int v() => 3; }
int main() { List<I> l = [A()]; return l.first.v(); }
''', 3);
  supported('generic class with dynamic usage', r'''
class Box { dynamic v; Box(this.v); }
int main() => Box(5).v;
''', 5);
  supported('generic list of user class', r'''
class A { int v; A(this.v); }
int main() { var l = <A>[A(1), A(2)]; return l.map((a) => a.v).reduce((a, b) => a + b); }
''', 3);
  supported(
    'class with named constructor and factory',
    r'''
class A { int x; A._(this.x); factory A.make() => A._(7); A.zero() : x = 0; }
List main() => [A.make().x, A.zero().x];
''',
    [7, 0],
  );
  supported('constructor body assignment to final late', r'''
class A { final int x; A(int v) : x = v * 2; }
int main() => A(4).x;
''', 8);
  supported('class instance in map value', r'''
class A { int v; A(this.v); }
int main() { var m = <String, A>{'a': A(3)}; return m['a']!.v; }
''', 3);
  supported('class instance method returns new instance', r'''
class A { int v; A(this.v); A next() => A(v + 1); }
int main() => A(1).next().next().v;
''', 3);
  supported('class with static factory list', r'''
class A { int v; A(this.v); static List<A> many(int n) { var l = <A>[]; for (var i = 0; i < n; i++) { l.add(A(i)); } return l; } }
int main() => A.many(4).length;
''', 4);
}

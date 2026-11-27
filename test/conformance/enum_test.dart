import 'support.dart';

void main() {
  supported('enum name', r'''
enum C { red, green } String main() => C.green.name;
''', 'green');
  supported('enum index', r'''
int main() { return C.blue.index; } enum C { red, green, blue }
''', 2);
  supported('enum values length', r'''
enum C { red, green, blue } int main() => C.values.length;
''', 3);
  supported(
    'enum values map name',
    r'''
enum C { red, green, blue } List main() => C.values.map((e) => e.name).toList();
''',
    ['red', 'green', 'blue'],
  );
  supported('enum equality', r'''
enum C { red, green } bool main() { var a = C.red; return a == C.red && a != C.green; }
''', true);
  supported('enum identical', r'''
enum C { red, green } bool main() { return identical(C.red, C.red); }
''', true); // real Dart: true
  supported('enum toString', r'''
enum C { red, green } String main() => C.red.toString();
''', 'C.red');
  supported('enum switch statement', r'''
enum C { red, green, blue } String f(C c) { switch (c) { case C.red: return 'r'; case C.green: return 'g'; case C.blue: return 'b'; } } String main() => f(C.green) + f(C.blue);
''', 'gb');
  supported('enum switch default', r'''
enum C { red, green, blue } int f(C c) { switch (c) { case C.red: return 1; default: return 0; } } int main() => f(C.red) * 10 + f(C.blue);
''', 10);
  supported('enum field and method', r'''
enum Planet { earth(3), mars(4); const Planet(this.order); final int order; int doubled() => order * 2; } int main() => Planet.mars.doubled() + Planet.earth.order;
''', 11);
  supported(
    'enum getter',
    r'''
enum C { a, b; bool get isA => this == C.a; } List main() => [C.a.isA, C.b.isA];
''',
    [true, false],
  );
  supported('enum static method and const', r'''
enum C { a, b; static C first() => C.a; } String main() => C.first().name;
''', 'a');
  supported('enum in map key and lookup', r'''
enum C { a, b } int main() { var m = {C.a: 1, C.b: 2}; return m[C.b]!; }
''', 2);
  supported('enum values index lookup', r'''
enum C { a, b, c } String main() => C.values[2].name;
''', 'c');
  supported('enum with named constructor args and string field', r'''
enum Color { red('R', 1), blue('B', 2); const Color(this.code, this.n); final String code; final int n; } String main() => Color.values.map((c) => '${c.code}${c.n}').join(',');
''', 'R1,B2');
  supported('enum compareTo and index compare', r'''
enum C { a, b, c } bool main() => C.a.index < C.c.index;
''', true);
  supported('enum hashCode equal', r'''
enum C { a, b } bool main() => C.a.hashCode == C.a.hashCode;
''', true);
  supported('enum as function parameter default', r'''
enum C { a, b } String f([C c = C.b]) => c.name; String main() => f();
''', 'b');
  supported('enum in ternary and nullable', r'''
enum C { a, b } String main() { C? c; return c == null ? 'none' : c.name; }
''', 'none');
  supported('enum switch expression style via map', r'''
enum C { a, b } int main() { const m = {C.a: 10, C.b: 20}; return m[C.a]! + m[C.b]!; }
''', 30);
  supported('enum in set', r'''
enum C { a, b } int main() { var s = {C.a, C.a, C.b}; return s.length; }
''', 2);
  gap(
    'enum byName',
    r'''
enum C { a, b } String main() => C.values.byName('b').name;
''',
    reason:
        r'''CompileError: Unknown method List.byName at "C.values.byName('b')" (file package:example/main.dart)''',
  ); // real Dart: b
  supported('enum implements interface', r'''
abstract class I { String hi(); } enum C implements I { a, b; String hi() => 'hi ' + name; } String main() => C.b.hi();
''', 'hi b'); // real Dart: hi b
  supported('enum static const field', r'''
enum C { a, b; static const d = C.b; } String main() => C.d.name;
''', 'b');
  supported('enum switch with fallthrough cases', r'''
enum C { a, b, c } int f(C c) { switch (c) { case C.a: case C.b: return 1; case C.c: return 2; } } int main() => f(C.a) + f(C.b) + f(C.c);
''', 4);
}

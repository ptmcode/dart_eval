import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported('var infers int and adds', r'''
int main() { var a = 5; a = a + 2; return a; }
''', 7);
  supported('final local holds value', r'''
int main() { final a = 7; return a * 2; }
''', 14);
  supported('const local holds value', r'''
int main() { const a = 3; const b = a * 4; return b; }
''', 12);
  supported('top-level const and final', r'''
const k = 10;
final f = k + 1;
int main() => k + f;
''', 21);
  supported('top-level mutable variable', r'''
int counter = 0;
int main() { counter++; counter += 5; return counter; }
''', 6);
  supported('int literal hex', r'''
int main() => 0xFF;
''', 255);
  supported('int literal large', r'''
int main() => 9007199254740991;
''', 9007199254740991);
  supported('int arithmetic negative literal', r'''
int main() => -5 + 2;
''', -3);
  supported('double literal and exponent', r'''
double main() => 1.5e3;
''', 1500.0);
  supported('double division of ints', r'''
double main() => 7 / 2;
''', 3.5);
  supported('int to double conversion', r'''
double main() { int a = 3; return a.toDouble(); }
''', 3.0);
  supported('double to int truncation', r'''
int main() => 3.99.toInt();
''', 3);
  supported(
    'double round floor ceil',
    r'''
List main() => [2.5.round(), 2.4.floor(), 2.1.ceil(), (-2.5).round()];
''',
    [3, 2, 3, -3],
  );
  supported(
    'num holds int then double',
    r'''
List main() { num n = 1; final a = n; n = 2.5; return [a, n]; }
''',
    [1, 2.5],
  );
  supported(
    'bool values',
    r'''
List main() => [true && false, true || false, !true];
''',
    [false, true, false],
  );
  supported('String basic', r'''
String main() { String s = 'hi'; return s + '!'; }
''', 'hi!');
  supported('nullable int default null', r'''
int? main() { int? a; return a; }
''', null);
  supported('nullable int assigned', r'''
int? main() { int? a; a = 4; return a; }
''', 4);
  supported('null-aware access on null', r'''
int? main() { String? s; return s?.length; }
''', null);
  supported('null-aware access on value', r'''
int? main() { String? s = 'abc'; return s?.length; }
''', 3);
  supported('if-null operator uses default', r'''
int main() { int? a; return a ?? 9; }
''', 9);
  supported('if-null operator keeps value', r'''
int main() { int? a = 0; return a ?? 9; }
''', 0);
  supported('if-null assign sets when null', r'''
int main() { int? a; a ??= 5; return a; }
''', 5);
  supported('if-null assign keeps when set', r'''
int main() { int? a = 1; a ??= 5; return a; }
''', 1);
  supported('null assertion on value', r'''
int main() { int? a = 3; return a!; }
''', 3);
  supportedThrows('null assertion on null throws', r'''
int main() { int? a; return a!; }
''');
  supported('late non-final assigned before use', r'''
int main() { late int a; a = 4; return a + 1; }
''', 5);
  supported('late non-final lazy initializer', r'''
int main() { late int a = 6 * 7; return a; }
''', 42);
  supported('late non-final lazy initializer runs once', r'''
int calls = 0;
int expensive() { calls++; return 5; }
int main() { late int a = expensive(); return a + a + calls; }
''', 11);
  supported('late final local assigned once', r'''
int main() { late final int a; a = 8; return a; }
''', 8);
  supported('late final lazy initializer', r'''
int main() { late final a = 11; return a; }
''', 11);
  supported('late final field assigned later then read', r'''
class A { late final int x; void init() { x = 3; } }
int main() { final a = A(); a.init(); return a.x; }
''', 3);
  supported('late field with initializer', r'''
class A { late int x = 4; }
int main() => A().x;
''', 4);
  supported('late non-final field assigned later', r'''
class A { late int x; }
int main() { final a = A(); a.x = 9; return a.x; }
''', 9);
  supported('late top-level variable', r'''
late int g;
int main() { g = 2; return g; }
''', 2);
  supported(
    'dynamic holds different types',
    r'''
List main() { dynamic d = 1; final a = d; d = 'x'; return [a, d]; }
''',
    [1, 'x'],
  );
  supported('dynamic method call', r'''
int main() { dynamic d = 'hello'; return d.length; }
''', 5);
  supported(
    'is int',
    r'''
List main() { Object o = 1; return [o is int, o is String, o is num]; }
''',
    [true, false, true],
  );
  supported(
    'is not',
    r'''
List main() { Object o = 'a'; return [o is! int, o is! String]; }
''',
    [true, false],
  );
  supported(
    'is double vs int literal',
    r'''
List main() { Object a = 1; Object b = 1.0; return [a is double, b is double, b is int]; }
''',
    [false, true, false],
  );
  supported(
    'is List and Map',
    r'''
List main() { Object a = [1]; Object b = {'a': 1}; return [a is List, a is Map, b is Map]; }
''',
    [true, false, true],
  );
  supported(
    'is null',
    r'''
List main() { Object? o; return [o is Null, o == null, o is int]; }
''',
    [true, true, false],
  );
  supported('as cast success', r'''
int main() { Object o = 5; return (o as int) + 1; }
''', 6);
  supportedThrows('as cast failure throws', r'''
String main() { Object o = 5; return o as String; }
''');
  gap('as cast nullable', r'''
int? main() { Object? o; return o as int?; }
''', reason: 'TypeError: Not a subtype of type int');
  supported('type promotion with is', r'''
int main() { Object o = 'abc'; if (o is String) { return o.length; } return -1; }
''', 3);
  supported('type promotion on nullable', r'''
int main() { int? a = 5; if (a != null) { return a + 1; } return 0; }
''', 6);
  wrongResult(
    'runtimeType toString',
    r'''
List main() => [1.runtimeType.toString(), 'a'.runtimeType.toString(), true.runtimeType.toString()];
''',
    dartResult: ['int', 'String', 'bool'],
    actual: [
      'Instance of \'Type\'',
      'Instance of \'Type\'',
      'Instance of \'Type\'',
    ],
  );
  supported(
    'Object equality',
    r'''
List main() { Object a = 'x'; return [a == 'x', identical(a, a)]; }
''',
    [true, true],
  );
  supported('int min max boundary arithmetic', r'''
int main() => 9223372036854775807;
''', 9223372036854775807);
  supported('int overflow wraps', r'''
int main() => 9223372036854775807 + 1;
''', -9223372036854775808);
  supported('int parse boundary hex via literal', r'''
int main() => -0x10;
''', -16);
  supported(
    'double special values',
    r'''
List main() => [double.nan.isNaN, double.infinity.isInfinite, (-1.0 / 0).isNegative];
''',
    [true, true, true],
  );
  supported(
    'double zero negative',
    r'''
List main() => [0.0 == -0.0, (-0.0).isNegative];
''',
    [true, true],
  );
  supported(
    'int isEven isOdd sign',
    r'''
List main() => [4.isEven, 3.isOdd, (-5).sign, 0.sign];
''',
    [true, true, -1, 0],
  );
  supported(
    'int abs and negate',
    r'''
List main() => [(-5).abs(), -(-3), (-2.5).abs()];
''',
    [5, 3, 2.5],
  );
  supported(
    'int clamp and compareTo',
    r'''
List main() => [15.clamp(0, 10), (-1).clamp(0, 10), 3.compareTo(5), 5.compareTo(5)];
''',
    [10, 0, -1, 0],
  );
  supported('int pow via num', r'''
num main() => 2.5.floor() + 1;
''', 3);
  supported(
    'int toString radix',
    r'''
List main() => [255.toString(), 255.toRadixString(16), 5.toRadixString(2)];
''',
    ['255', 'ff', '101'],
  );
  supported('int gcd', r'''
int main() => 12.gcd(18);
''', 6);
  supported(
    'num remainder',
    r'''
List main() => [(-7).remainder(3), 7.5.remainder(2)];
''',
    [-1, 1.5],
  );
  supported('var inferred list type', r'''
int main() { var l = [1, 2, 3]; l.add(4); return l.length; }
''', 4);
  supported('var inferred map type', r'''
int main() { var m = {'a': 1}; m['b'] = 2; return m.length; }
''', 2);
  supported('var inferred set type', r'''
int main() { var s = {1, 2}; s.add(2); return s.length; }
''', 2);
  supported('empty map literal is map', r'''
bool main() { var m = <String, int>{}; return m is Map; }
''', true);
  supported('empty set literal', r'''
bool main() { var s = <int>{}; return s.isEmpty; }
''', true);
  supported('typed collection literal', r'''
int main() { var l = <int>[]; l.add(1); return l.first; }
''', 1);
  supported('shadowing in nested block', r'''
int main() { var a = 1; { var a = 2; a++; } return a; }
''', 1);
  supported('multiple declaration in one statement', r'''
int main() { var a = 1, b = 2, c = 3; return a + b + c; }
''', 6);
  supported('null comparison with identical', r'''
bool main() { Object? a; return identical(a, null); }
''', true);
  supported('Object? holding null prints interpolation', r'''
String main() { Object? a; return '$a'; }
''', 'null');
  supported('nullable int arithmetic after promotion', r'''
int main() { int? a = 2; int? b = 3; return a + b; }
''', 5);
  supported('bool to string', r'''
String main() => true.toString() + false.toString();
''', 'truefalse');
  supported(
    'num type check',
    r'''
List main() { num a = 3; num b = 3.5; return [a is int, b is double, a is num]; }
''',
    [true, true, true],
  );
  supported('typed local function variable', r'''
int main() { int Function(int) f = (x) => x + 1; return f(1); }
''', 2);
  supported('final field in class', r'''
class P { final int x; P(this.x); }
int main() => P(3).x;
''', 3);
  supported('Never-null local var with type annotation', r'''
String main() { String a = 'x'; String b = a; return b; }
''', 'x');
  supportedThrows('int division by zero throws', r'''
int main() => 1 ~/ 0;
''');
  supported('double division by zero is infinity', r'''
double main() => 1 / 0;
''', double.infinity);
  supportedThrows('int modulo by zero throws', r'''
int main() => 1 % 0;
''');
  supported('int literal 2^31 minus 1', r'''
int main() => 2147483647;
''', 2147483647);
  supported('int literal 2^31', r'''
int main() => 2147483648;
''', 2147483648);
  supported('int literal 2^32', r'''
int main() => 4294967296;
''', 4294967296);
  supported('int literal 2^53', r'''
int main() => 9007199254740992;
''', 9007199254740992);
  supported('int computed beyond 32 bits', r'''
int main() { var a = 65536; return a * a; }
''', 4294967296);
  supported('int computed beyond 53 bits', r'''
int main() { var a = 4294967296; return a * a * 2; }
''', 0);
  supported('negative int literal beyond 32 bits', r'''
int main() => -4294967296;
''', -4294967296);
}

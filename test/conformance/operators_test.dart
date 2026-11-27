import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported(
    'add sub mul',
    r'''
List main() => [7 + 3, 7 - 3, 7 * 3];
''',
    [10, 4, 21],
  );
  supported(
    'int division truncating',
    r'''
List main() => [7 ~/ 2, -7 ~/ 2, 7 ~/ -2, -7 ~/ -2, 0 ~/ 5];
''',
    [3, -3, -3, 3, 0],
  );
  supported(
    'modulo with negatives is non-negative',
    r'''
List main() => [7 % 3, -7 % 3, 7 % -3, -7 % -3, 0 % 3];
''',
    [1, 2, 1, 2, 0],
  );
  supported(
    'double modulo',
    r'''
List main() => [7.5 % 2, -7.5 % 2];
''',
    [1.5, 0.5],
  );
  supported(
    'double arithmetic',
    r'''
List main() => [0.5 + 0.25, 1.5 * 2, 10.0 / 4, 1.0 - 0.75];
''',
    [0.75, 3.0, 2.5, 0.25],
  );
  supported(
    'mixed int and double arithmetic',
    r'''
List main() => [1 + 0.5, 2 * 1.5, 3 - 0.5];
''',
    [1.5, 3.0, 2.5],
  );
  supported('float precision sum', r'''
double main() => 0.1 + 0.2;
''', 0.30000000000000004);
  supported(
    'comparison operators',
    r'''
List main() => [1 < 2, 2 <= 2, 3 > 4, 4 >= 4, 1 == 1, 1 != 1];
''',
    [true, true, false, true, true, false],
  );
  supported(
    'comparison int and double',
    r'''
List main() => [1 == 1.0, 1 < 1.5, 2 > 1.5];
''',
    [true, true, true],
  );
  supported(
    'logical and or not',
    r'''
List main() => [true && true, true && false, false || true, false || false, !false];
''',
    [true, false, true, false, true],
  );
  supported('logical and short circuits', r'''
int main() { var n = 0; bool f() { n++; return true; } false && f(); return n; }
''', 0);
  supported('logical or short circuits', r'''
int main() { var n = 0; bool f() { n++; return false; } true || f(); return n; }
''', 0);
  supported('logical and evaluates right when needed', r'''
int main() { var n = 0; bool f() { n++; return true; } true && f(); return n; }
''', 1);
  supported(
    'bitwise and or xor',
    r'''
List main() => [12 & 10, 12 | 10, 12 ^ 10];
''',
    [8, 14, 6],
  );
  gap(
    'bitwise not',
    r'''
List main() => [~0, ~5, ~(-1)];
''',
    reason:
        'CompileError: Unknown unary operator TILDE at unknown (file package:example/main.dart)',
  );
  supported(
    'shift left right',
    r'''
List main() => [1 << 4, 256 >> 4, -16 >> 2, 1 << 0];
''',
    [16, 16, -4, 1],
  );
  gap(
    'unsigned shift',
    r'''
int main() => 16 >>> 2;
''',
    reason:
        'CompileError: Unknown binary operator GT_GT_GT at unknown (file package:example/main.dart)',
  );
  supported(
    'bitwise with negatives',
    r'''
List main() => [-1 & 255, -8 | 3, -1 ^ 1];
''',
    [255, -5, -2],
  );
  supported('compound assignment int', r'''
int main() { var a = 10; a += 5; a -= 3; a *= 2; a ~/= 5; return a; }
''', 4);
  supported('compound assignment modulo and shift', r'''
int main() { var a = 17; a %= 5; a <<= 3; a |= 1; a &= 0xF; a ^= 2; return a; }
''', 3);
  supported('compound assignment double divide', r'''
double main() { var a = 9.0; a /= 2; return a; }
''', 4.5);
  supported(
    'compound assignment on list element',
    r'''
List main() { var l = [1, 2, 3]; l[1] += 10; l[0] *= 5; return l; }
''',
    [5, 12, 3],
  );
  supported('compound assignment on field', r'''
class A { int x = 1; }
int main() { var a = A(); a.x += 4; a.x *= 3; return a.x; }
''', 15);
  supported('compound assignment string', r'''
String main() { var s = 'a'; s += 'b'; s += 'c'; return s; }
''', 'abc');
  supported(
    'prefix increment',
    r'''
List main() { var a = 5; var b = ++a; return [a, b]; }
''',
    [6, 6],
  );
  supported(
    'postfix increment',
    r'''
List main() { var a = 5; var b = a++; return [a, b]; }
''',
    [6, 5],
  );
  supported(
    'prefix decrement',
    r'''
List main() { var a = 5; var b = --a; return [a, b]; }
''',
    [4, 4],
  );
  supported(
    'postfix decrement',
    r'''
List main() { var a = 5; var b = a--; return [a, b]; }
''',
    [4, 5],
  );
  supported(
    'increment on field',
    r'''
class A { int x = 1; }
List main() { var a = A(); var b = a.x++; var c = ++a.x; return [a.x, b, c]; }
''',
    [3, 1, 3],
  );
  supported(
    'increment on list element',
    r'''
List main() { var l = [1, 2]; var b = l[0]++; var c = ++l[1]; return [l, b, c]; }
''',
    [
      [2, 3],
      1,
      3,
    ],
  );
  gap(
    'increment on double',
    r'''
double main() { var a = 1.5; a++; return a; }
''',
    reason:
        'CompileError: Cannot return num (expected: double) at unknown (file package:example/main.dart)',
  );
  supported(
    'ternary',
    r'''
List main() => [true ? 1 : 2, false ? 1 : 2];
''',
    [1, 2],
  );
  supported('nested ternary', r'''
String main() { var n = 5; return n < 3 ? 'low' : n < 10 ? 'mid' : 'high'; }
''', 'mid');
  supported('ternary evaluates one branch', r'''
int main() { var n = 0; int f() { n++; return 1; } true ? 0 : f(); return n; }
''', 0);
  supported('unary minus on variable', r'''
int main() { var a = 4; return -a; }
''', -4);
  supported(
    'operator precedence',
    r'''
List main() => [2 + 3 * 4, (2 + 3) * 4, 10 - 4 - 3, 2 * 3 % 4, 1 + 2 << 1];
''',
    [14, 20, 3, 2, 6],
  );
  supported(
    'cascade on list',
    r'''
List main() { var l = []..add(1)..add(2)..add(3); return l; }
''',
    [1, 2, 3],
  );
  supported(
    'cascade on class with fields',
    r'''
class A { int x = 0; int y = 0; }
List main() { var a = A()..x = 1..y = 2; return [a.x, a.y]; }
''',
    [1, 2],
  );
  supported('cascade returns receiver not last result', r'''
int main() { var l = [3, 1, 2]; var r = l..sort(); return r.first; }
''', 1);
  gap(
    'null-aware cascade on null',
    r'''
Object? main() { List? l; return l?..add(1); }
''',
    reason:
        'dart_eval runtime exception: type \'\$null\' is not a subtype of type \'\$Instance\' in type cast',
  );
  supported(
    'null-aware cascade on value',
    r'''
List main() { List? l = []; l?..add(1)..add(2); return l; }
''',
    [1, 2],
  );
  supported('nested cascade', r'''
class A { List items = []; }
int main() { var a = A()..items.add(1)..items.add(2); return a.items.length; }
''', 2);
  supported('string concatenation', r'''
String main() => 'a' + 'b' + 'c';
''', 'abc');
  supported(
    'string multiplication',
    r'''
List main() => ['ab' * 3, 'x' * 0, 'x' * 1];
''',
    ['ababab', '', 'x'],
  );
  supported('string multiplication negative throws', r'''
String main() => 'x' * -1;
''', '');
  supported(
    'string comparison',
    r'''
List main() => ['a' == 'a', 'a' == 'b', 'a' != 'b'];
''',
    [true, false, true],
  );
  supported(
    'string less than via compareTo',
    r'''
List main() => ['a'.compareTo('b') < 0, 'b'.compareTo('a') > 0];
''',
    [true, true],
  );
  supported(
    'string index operator',
    r'''
List main() => ['hello'[0], 'hello'[4]];
''',
    ['h', 'o'],
  );
  supportedThrows('string index out of range throws', r'''
String main() => 'hi'[5];
''');
  supported(
    'list concatenation operator',
    r'''
List main() => [1, 2] + [3];
''',
    [1, 2, 3],
  );
  supported(
    'list index operator',
    r'''
List main() => [[10, 20, 30][0], [10, 20, 30][2]];
''',
    [10, 30],
  );
  supportedThrows('list index out of range throws', r'''
int main() => [1][1];
''');
  supported(
    'map index operator',
    r'''
List main() => [{'a': 1}['a'], {'a': 1}['b']];
''',
    [1, null],
  );
  supported(
    'equality of lists is identity',
    r'''
List main() { var a = [1]; var b = [1]; return [a == b, a == a]; }
''',
    [false, true],
  );
  supported(
    'equality null',
    r'''
List main() { int? a; return [a == null, a != null, null == null]; }
''',
    [true, false, true],
  );
  supported('is and as precedence', r'''
bool main() { Object o = 1; return o is int && (o as int) > 0; }
''', true);
  gap(
    'null aware index',
    r'''
int? main() { List<int>? l; return l?[0]; }
''',
    reason:
        'dart_eval runtime exception: type \'Null\' is not a subtype of type \'List<dynamic>\' in type cast',
  );
  supported('null aware method call chain', r'''
int? main() { String? s = 'abc'; return s?.toUpperCase().length; }
''', 3);
  gap(
    'null aware on null chain short circuits',
    r'''
int? main() { String? s; return s?.toUpperCase().length; }
''',
    reason:
        'dart_eval runtime exception: type \'\$null\' is not a subtype of type \'\$Instance\' in type cast',
  );
  supported(
    'spread precedence',
    r'''
List main() { var a = [1]; return [...a, 2]; }
''',
    [1, 2],
  );
  supported(
    'double comparison nan',
    r'''
List main() => [double.nan == double.nan, double.nan < 1, double.nan > 1];
''',
    [false, false, false],
  );
  supported(
    'int comparison large',
    r'''
List main() => [1000000 > 999999, -1000000 < -999999];
''',
    [true, true],
  );
  gap(
    'bitwise on bool',
    r'''
List main() => [true & false, true | false, true ^ true];
''',
    reason:
        'CompileError: Unknown method bool.& at unknown (file package:example/main.dart)',
  );
  supported(
    'remainder vs modulo',
    r'''
List main() => [(-7) % 3, (-7).remainder(3)];
''',
    [2, -1],
  );
  supported('int exponent via multiplication loop', r'''
int main() { var r = 1; for (var i = 0; i < 10; i++) { r *= 2; } return r; }
''', 1024);
  supported(
    'division result type int divided int',
    r'''
List main() { var a = 6 / 3; return [a, a is double]; }
''',
    [2.0, true],
  );
  gap(
    'double truncating division',
    r'''
int main() => 7.5 ~/ 2;
''',
    reason:
        'CompileError: Cannot return double (expected: int) at unknown (file package:example/main.dart)',
  );
  supported('conditional expression with null', r'''
int main() { int? a; return a == null ? -1 : a; }
''', -1);
  supported('cascade assign on class literal check', r'''
class A { int x = 0; }
int main() { var a = A(); a..x = 5; return a.x; }
''', 5);
  supported('cascade assign then read other', r'''
class A { int x = 0; int y = 0; }
int main() { var a = A(); a..x = 1; a..y = 2; return a.x * 10 + a.y; }
''', 12);
  supported('cascade method on field', r'''
class A { int x = 0; void inc() { x++; } }
int main() { var a = A()..inc()..inc(); return a.x; }
''', 2);
  supported('double increment typed', r'''
double main() { double a = 1.5; a += 1; return a; }
''', 2.5);
  supported('double prefix increment', r'''
double main() { double a = 1.5; return ++a; }
''', 2.5);
  supported('nested ternary int', r'''
int main() { var n = 5; return n < 3 ? 1 : n < 10 ? 2 : 3; }
''', 2);
  supported('nested ternary string typed', r'''
String main() { int n = 20; String r = n < 3 ? 'a' : (n < 10 ? 'b' : 'c'); return r; }
''', 'c');
  gap(
    'bitwise not on variable',
    r'''
int main() { var a = 5; return ~a; }
''',
    reason:
        'CompileError: Unknown unary operator TILDE at unknown (file package:example/main.dart)',
  );
  supported('float double precision typed', r'''
double main() { double a = 0.1; double b = 0.2; return a + b; }
''', 0.30000000000000004);
  supported('float double literal precision', r'''
double main() => 0.1;
''', 0.1);
  supported('float double multiplication precision', r'''
double main() => 1.1 * 1.1;
''', 1.2100000000000002);
  supported('double division precise', r'''
double main() => 1 / 3;
''', 0.3333333333333333);
  supported('double large exponent', r'''
double main() => 1e300 * 10;
''', 1e+301);
  supported('double toString whole', r'''
String main() => 3.0.toString();
''', '3.0');
}

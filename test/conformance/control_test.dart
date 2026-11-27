import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported('if true branch', r'''
int main() { if (1 < 2) { return 1; } else { return 2; } }
''', 1);
  supported('if else branch', r'''
int main() { if (1 > 2) { return 1; } else { return 2; } }
''', 2);
  supported('if without else', r'''
int main() { var a = 0; if (true) a = 5; return a; }
''', 5);
  supported('else if chain first match', r'''
String main() { var n = 5; if (n < 0) { return 'neg'; } else if (n == 0) { return 'zero'; } else if (n < 10) { return 'small'; } else { return 'big'; } }
''', 'small');
  supported('else if chain fall to else', r'''
String main() { var n = 50; if (n < 0) { return 'neg'; } else if (n == 0) { return 'zero'; } else if (n < 10) { return 'small'; } else { return 'big'; } }
''', 'big');
  supported('for loop sum', r'''
int main() { var s = 0; for (var i = 0; i < 5; i++) { s += i; } return s; }
''', 10);
  supported('for loop zero iterations', r'''
int main() { var s = 0; for (var i = 0; i < 0; i++) { s++; } return s; }
''', 0);
  supported('for loop one iteration', r'''
int main() { var s = 0; for (var i = 0; i < 1; i++) { s++; } return s; }
''', 1);
  supported(
    'for loop counting down',
    r'''
List main() { var l = []; for (var i = 3; i > 0; i--) { l.add(i); } return l; }
''',
    [3, 2, 1],
  );
  supported(
    'for loop with step',
    r'''
List main() { var l = []; for (var i = 0; i < 10; i += 3) { l.add(i); } return l; }
''',
    [0, 3, 6, 9],
  );
  supported('for loop multiple variables', r'''
int main() { var s = 0; for (var i = 0, j = 10; i < j; i++, j--) { s++; } return s; }
''', 5);
  supported('for loop without init', r'''
int main() { var i = 0; for (; i < 3; i++) {} return i; }
''', 3);
  supported('for loop empty condition with break', r'''
int main() { var i = 0; for (;;) { if (i >= 4) break; i++; } return i; }
''', 4);
  supported('nested for loops', r'''
int main() { var c = 0; for (var i = 0; i < 3; i++) { for (var j = 0; j < 4; j++) { c++; } } return c; }
''', 12);
  supported('for-in over list', r'''
int main() { var s = 0; for (var x in [1, 2, 3]) { s += x; } return s; }
''', 6);
  supported('for-in over empty list', r'''
int main() { var s = 0; for (var x in <int>[]) { s += x; } return s; }
''', 0);
  supported('for-in over set', r'''
int main() { var s = 0; for (var x in {1, 2, 3}) { s += x; } return s; }
''', 6);
  supported(
    'for-in over map entries',
    r'''
List main() { var l = []; for (var e in {'a': 1, 'b': 2}.entries) { l.add('${e.key}=${e.value}'); } return l; }
''',
    ['a=1', 'b=2'],
  );
  supported(
    'for-in over map keys',
    r'''
List main() { var l = []; for (var k in {'a': 1, 'b': 2}.keys) { l.add(k); } return l; }
''',
    ['a', 'b'],
  );
  supported('for-in over map values', r'''
int main() { var s = 0; for (var v in {'a': 1, 'b': 2}.values) { s += v; } return s; }
''', 3);
  gap(
    'for-in over string runes',
    r'''
List main() { var l = []; for (var r in 'ab'.runes) { l.add(r); } return l; }
''',
    reason:
        'dart_eval runtime exception: type \'String\' is not a subtype of type \'\$Instance\' in type cast',
  );
  supported('for-in over range generated list', r'''
int main() { var s = 0; for (var x in List.generate(5, (i) => i * 2)) { s += x; } return s; }
''', 20);
  supported('for-in with final variable', r'''
int main() { var s = 0; for (final x in [4, 5]) { s += x; } return s; }
''', 9);
  supported('for-in with existing variable', r'''
int main() { int x = 0; var s = 0; for (x in [4, 5]) { s += x; } return s + x; }
''', 14);
  supported('while loop', r'''
int main() { var i = 0; while (i < 5) { i++; } return i; }
''', 5);
  supported('while loop never runs', r'''
int main() { var i = 0; while (false) { i++; } return i; }
''', 0);
  supported('do while runs once', r'''
int main() { var i = 0; do { i++; } while (false); return i; }
''', 1);
  supported('do while loops', r'''
int main() { var i = 0; do { i += 2; } while (i < 7); return i; }
''', 8);
  supported('break in for', r'''
int main() { var s = 0; for (var i = 0; i < 10; i++) { if (i == 4) break; s += i; } return s; }
''', 6);
  supported('continue in for', r'''
int main() { var s = 0; for (var i = 0; i < 6; i++) { if (i % 2 == 0) continue; s += i; } return s; }
''', 9);
  supported('break in while', r'''
int main() { var i = 0; while (true) { i++; if (i == 3) break; } return i; }
''', 3);
  supported('continue in while', r'''
int main() { var i = 0; var s = 0; while (i < 6) { i++; if (i % 2 == 0) continue; s += i; } return s; }
''', 9);
  supported('break in do while', r'''
int main() { var i = 0; do { i++; if (i == 2) break; } while (i < 10); return i; }
''', 2);
  supported('continue in do while', r'''
int main() { var i = 0; var s = 0; do { i++; if (i == 2) continue; s += i; } while (i < 4); return s; }
''', 8);
  supported('break in for-in', r'''
int main() { var s = 0; for (var x in [1, 2, 3, 4]) { if (x == 3) break; s += x; } return s; }
''', 3);
  supported('continue in for-in', r'''
int main() { var s = 0; for (var x in [1, 2, 3, 4]) { if (x == 3) continue; s += x; } return s; }
''', 7);
  supported('labeled break outer', r'''
int main() { var c = 0; outer: for (var i = 0; i < 3; i++) { for (var j = 0; j < 3; j++) { if (j == 1) break outer; c++; } } return c; }
''', 1);
  supported('labeled continue outer', r'''
int main() { var c = 0; outer: for (var i = 0; i < 3; i++) { for (var j = 0; j < 3; j++) { if (j == 1) continue outer; c++; } } return c; }
''', 3);
  supported('labeled break on while', r'''
int main() { var c = 0; a: while (true) { while (true) { c++; if (c > 2) break a; } } return c; }
''', 3);
  gap(
    'labeled block break',
    r'''
int main() { var c = 0; blk: { c = 1; if (c == 1) break blk; c = 2; } return c; }
''',
    reason:
        'CompileError: Unknown statement type LabeledStatementImpl at unknown (file package:example/main.dart)',
  );
  supported('return inside loop', r'''
int main() { for (var i = 0; i < 10; i++) { if (i == 7) return i; } return -1; }
''', 7);
  supported('switch statement matches case', r'''
String main() { var n = 2; switch (n) { case 1: return 'one'; case 2: return 'two'; default: return 'other'; } }
''', 'two');
  supported('switch statement default', r'''
String main() { var n = 9; switch (n) { case 1: return 'one'; default: return 'other'; } }
''', 'other');
  supported('switch statement no match no default', r'''
int main() { var r = 0; switch (5) { case 1: r = 1; } return r; }
''', 0);
  supported('switch statement shared cases', r'''
String main() { var n = 2; switch (n) { case 1: case 2: case 3: return 'low'; default: return 'high'; } }
''', 'low');
  supported('switch statement break', r'''
int main() { var r = 0; switch (1) { case 1: r = 10; break; case 2: r = 20; break; } return r; }
''', 10);
  supported('switch statement on string', r'''
String main() { switch ('b') { case 'a': return 'A'; case 'b': return 'B'; default: return '?'; } }
''', 'B');
  supported('switch statement on enum', r'''
enum C { r, g, b }
String main() { switch (C.g) { case C.r: return 'red'; case C.g: return 'green'; case C.b: return 'blue'; } }
''', 'green');
  gap(
    'switch statement continue label',
    r'''
int main() { var r = 0; switch (1) { case 1: r += 1; continue two; two: case 2: r += 10; break; } return r; }
''',
    reason:
        'CompileError: Unknown statement type ContinueStatementImpl at unknown (file package:example/main.dart)',
  );
  supported('switch expression', r'''
String main() { var n = 3; return switch (n) { 1 => 'one', 2 => 'two', 3 => 'three', _ => 'many' }; }
''', 'three');
  supported('switch expression default', r'''
String main() { var n = 30; return switch (n) { 1 => 'one', _ => 'many' }; }
''', 'many');
  supported('switch expression with guard', r'''
String main() { var n = 15; return switch (n) { < 10 => 'small', >= 10 && < 20 => 'mid', _ => 'big' }; }
''', 'mid');
  supported('switch expression on string', r'''
int main() { return switch ('b') { 'a' => 1, 'b' => 2, _ => 0 }; }
''', 2);
  supported('switch expression on enum', r'''
enum C { r, g, b }
int main() { return switch (C.b) { C.r => 1, C.g => 2, C.b => 3 }; }
''', 3);
  supported('switch expression with when clause', r'''
String main() { var n = 4; return switch (n) { int x when x.isEven => 'even', _ => 'odd' }; }
''', 'even');
  supported('switch expression with record destructuring', r'''
String main() { var p = (1, 2); return switch (p) { (0, 0) => 'origin', (var x, var y) => 'p$x$y' }; }
''', 'p12');
  supported('switch expression type pattern', r'''
String main() { Object o = 5; return switch (o) { String s => 'str', int i => 'int', _ => 'other' }; }
''', 'int');
  supported('switch statement with pattern', r'''
String main() { Object o = 'x'; switch (o) { case int i: return 'int'; case String s: return 'string $s'; default: return 'other'; } }
''', 'string x');
  supported('switch statement with when guard', r'''
String main() { var n = 7; switch (n) { case int x when x > 5: return 'big'; default: return 'small'; } }
''', 'big');
  supported('if-case type pattern', r'''
String main() { Object o = 5; if (o case int i) { return 'int $i'; } return 'no'; }
''', 'int 5');
  supported('if-case fails', r'''
String main() { Object o = 'a'; if (o case int i) { return 'int $i'; } return 'no'; }
''', 'no');
  supported('if-case with guard', r'''
String main() { Object o = 5; if (o case int i when i > 10) { return 'big'; } return 'small'; }
''', 'small');
  supported('if-case list destructuring', r'''
int main() { var l = [1, 2, 3]; if (l case [var a, var b, var c]) { return a + b + c; } return -1; }
''', 6);
  supported('if-case list length mismatch', r'''
int main() { var l = [1, 2]; if (l case [var a, var b, var c]) { return a + b + c; } return -1; }
''', -1);
  supported('if-case list rest pattern', r'''
int main() { var l = [1, 2, 3, 4]; if (l case [var a, ...var rest]) { return a * 100 + rest.length; } return -1; }
''', 103);
  supported('if-case map destructuring', r'''
int main() { var m = {'a': 1, 'b': 2}; if (m case {'a': var a, 'b': var b}) { return a + b; } return -1; }
''', 3);
  supported('if-case record destructuring', r'''
int main() { var r = (1, 2); if (r case (var a, var b)) { return a + b; } return -1; }
''', 3);
  supported('if-case named record destructuring', r'''
int main() { var r = (x: 1, y: 2); if (r case (x: var a, y: var b)) { return a * 10 + b; } return -1; }
''', 12);
  supported('if-case null check pattern', r'''
int main() { int? a = 5; if (a case var x?) { return x; } return -1; }
''', 5);
  supported('pattern declaration list', r'''
int main() { var [a, b] = [1, 2]; return a + b; }
''', 3);
  supported('pattern declaration record', r'''
int main() { var (a, b) = (3, 4); return a * b; }
''', 12);
  gap(
    'pattern declaration map',
    r'''
int main() { var {'k': v} = {'k': 9}; return v; }
''',
    reason:
        'CompileError: Refutable patterns can\'t be used in an irrefutable context.Try using an if-case, a \'switch\' statement, or a \'switch\' expression instead. at "var {',
  );
  supported(
    'pattern assignment swap',
    r'''
List main() { var a = 1; var b = 2; (a, b) = (b, a); return [a, b]; }
''',
    [2, 1],
  );
  gap(
    'pattern object destructuring',
    r'''
class P { final int x; final int y; P(this.x, this.y); }
int main() { var P(x: a, y: b) = P(3, 4); return a + b; }
''',
    reason:
        'CompileError: Unsupported pattern type: ObjectPatternImpl at unknown (file package:example/main.dart)',
  );
  supported('switch object pattern', r'''
class P { final int x; P(this.x); }
String main() { Object o = P(5); return switch (o) { P(x: 5) => 'five', _ => 'no' }; }
''', 'five');
  supported('switch list pattern', r'''
String main() { var l = [1, 2]; return switch (l) { [] => 'empty', [var a] => 'one', [var a, var b] => 'two', _ => 'many' }; }
''', 'two');
  supported('switch logical or pattern', r'''
String main() { return switch (3) { 1 || 2 => 'low', 3 || 4 => 'mid', _ => 'hi' }; }
''', 'mid');
  supported('switch relational patterns', r'''
String main() { return switch (5) { < 0 => 'neg', == 0 => 'zero', > 0 => 'pos', _ => 'nan' }; }
''', 'pos');
  supported('switch cast pattern', r'''
int main() { Object o = 5; var n = o as int; return n; }
''', 5);
  supported('assert passes', r'''
int main() { assert(1 < 2); return 1; }
''', 1);
  supported('assert with message passes', r'''
int main() { assert(true, 'msg'); return 2; }
''', 2);
  gap(
    'loop variable scope per iteration for closures',
    r'''
List main() { var fs = []; for (var i = 0; i < 3; i++) { fs.add(() => i); } return fs.map((f) => f()).toList(); }
''',
    reason:
        'CompileError: Cannot call f as it is not a valid method at unknown (file package:example/main.dart)',
  );
  gap(
    'while closure capture of outer',
    r'''
List main() { var fs = []; var i = 0; while (i < 3) { var j = i; fs.add(() => j); i++; } return fs.map((f) => f()).toList(); }
''',
    reason:
        'CompileError: Cannot call f as it is not a valid method at unknown (file package:example/main.dart)',
  );
  gap(
    'for-in closure capture',
    r'''
List main() { var fs = []; for (var x in [1, 2, 3]) { fs.add(() => x * 10); } return fs.map((f) => f()).toList(); }
''',
    reason:
        'CompileError: Cannot call f as it is not a valid method at unknown (file package:example/main.dart)',
  );
  supported('nested loops with break only inner', r'''
int main() { var c = 0; for (var i = 0; i < 3; i++) { for (var j = 0; j < 10; j++) { if (j == 2) break; c++; } } return c; }
''', 6);
  supported('large loop count', r'''
int main() { var s = 0; for (var i = 0; i < 100000; i++) { s += 1; } return s; }
''', 100000);
  supported(
    'for-in over map entries via variable',
    r'''
List main() { var m = {'a': 1, 'b': 2}; var l = []; for (var e in m.entries) { l.add('${e.key}=${e.value}'); } return l; }
''',
    ['a=1', 'b=2'],
  );
  supported(
    'for-in over typed map entries',
    r'''
List main() { Map<String, int> m = {'a': 1, 'b': 2}; var l = []; for (var e in m.entries) { l.add(e.key); l.add(e.value); } return l; }
''',
    ['a', 1, 'b', 2],
  );
  supported(
    'for-in over map keys via variable',
    r'''
List main() { var m = {'a': 1, 'b': 2}; var l = []; for (var k in m.keys) { l.add(k); } return l; }
''',
    ['a', 'b'],
  );
  supported('for-in over map values via variable', r'''
int main() { var m = {'a': 1, 'b': 2}; var s = 0; for (var v in m.values) { s += v; } return s; }
''', 3);
  gap('for-in over string runes via variable', r'''
List main() { var str = 'ab'; var l = []; for (var r in str.runes) { l.add(r); } return l; }
''', reason: 'dart_eval runtime exception: UnimplementedError: \$Object.runes');
  gap('closures in loop with typed function list', r'''
List main() { List<int Function()> fs = []; for (var i = 0; i < 3; i++) { fs.add(() => i); } return [fs[0](), fs[1](), fs[2]()]; }
''', reason: 'RuntimeException (toString() overflowed the stack)');
  gap('closures in while with typed function list', r'''
List main() { List<int Function()> fs = []; var i = 0; while (i < 3) { var j = i; fs.add(() => j); i++; } return [fs[0](), fs[1](), fs[2]()]; }
''', reason: 'RuntimeException (toString() overflowed the stack)');
  gap('closures in for-in with typed function list', r'''
List main() { List<int Function()> fs = []; for (var x in [1, 2, 3]) { fs.add(() => x * 10); } return [fs[0](), fs[1](), fs[2]()]; }
''', reason: 'RuntimeException (toString() overflowed the stack)');
  supported('continue in for minimal', r'''
int main() { var s = 0; for (var i = 0; i < 3; i++) { if (i == 1) continue; s += i; } return s; }
''', 2);
  supported('break inside nested loop only inner minimal', r'''
int main() { var c = 0; for (var i = 0; i < 2; i++) { for (var j = 0; j < 5; j++) { if (j == 2) break; c++; } } return c; }
''', 4);
  supported('break inside nested loop with literal bound', r'''
int main() { var c = 0; for (var i = 0; i < 3; i++) { for (var j = 0; j < 3; j++) { if (j == 1) break; c++; } } return c; }
''', 3);
  supported('switch statement on int returns in each branch', r'''
int main() { switch (3) { case 3: return 30; default: return 0; } }
''', 30);
  supported('if-case in function returning bool via helper', r'''
bool is5(Object o) { if (o case 5) { return true; } return false; }
bool main() => is5(5);
''', true);
  supported('pattern var list longer', r'''
int main() { var [a, b, c] = [1, 2, 3]; return a * 100 + b * 10 + c; }
''', 123);
  supported('pattern nested list', r'''
int main() { List<dynamic> l = [1, [2, 3]]; var [a, [b, c]] = l; return (a as int) + (b as int) + (c as int); }
''', 6);
  supported('pattern nested record', r'''
int main() { var (a, (b, c)) = (1, (2, 3)); return a + b + c; }
''', 6);
  supported('switch statement guard with default', r'''
String main() { Object o = 5; switch (o) { case int i when i > 10: return 'big'; case int i: return 'int'; default: return 'other'; } }
''', 'int');
  wrongResult(
    'loop closure capture two calls summed',
    r'''
int main() { var fs = <int Function()>[]; for (var i = 0; i < 2; i++) { fs.add(() => i); } var a = fs[0](); var b = fs[1](); return a * 10 + b; }
''',
    dartResult: 1,
    actual: 0,
  );
  supported('loop closure capture last element', r'''
int main() { var fs = <int Function()>[]; for (var i = 0; i < 3; i++) { fs.add(() => i); } return fs[2](); }
''', 2);
  supported('loop closure capture first element', r'''
int main() { var fs = <int Function()>[]; for (var i = 0; i < 3; i++) { fs.add(() => i); } return fs[0](); }
''', 0);
  gap('loop closure capture of per-iteration copy', r'''
int main() { var fs = <int Function()>[]; for (var i = 0; i < 3; i++) { var j = i * 2; fs.add(() => j); } return fs[0]() + fs[1]() * 10 + fs[2]() * 100; }
''', reason: 'RuntimeException (toString() overflowed the stack)');
}

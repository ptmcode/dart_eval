import 'support.dart';

void main() {
  supported('switch expression relational and logical and patterns', r'''
String main() { var n = 15; return switch (n) { < 10 => 'small', >= 10 && < 20 => 'mid', _ => 'big' }; }
''', 'mid');
  supported(
    'switch expression bound of three arms uses guard order',
    r'''
String f(int n) => switch (n) { 0 => 'zero', int x when x < 0 => 'neg', int x when x.isEven => 'even', _ => 'odd' }; List main() => [f(0), f(-4), f(4), f(7)];
''',
    ['zero', 'neg', 'even', 'odd'],
  );
  supported('switch expression result used in arithmetic', r'''
int main() { var s = 'b'; return 10 * switch (s) { 'a' => 1, 'b' => 2, _ => 0 } + 1; }
''', 21);
  supported('switch expression nested', r'''
String main() { var a = 1; var b = 2; return switch (a) { 1 => switch (b) { 2 => 'one-two', _ => 'one-other' }, _ => 'other' }; }
''', 'one-two');
  supported('switch expression returns expression of mixed numeric', r'''
num main() { var n = 1; return switch (n) { 1 => 1, _ => 2.5 }; }
''', 1);
  supported('switch expression on nullable null pattern', r'''
String main() { int? v; return switch (v) { null => 'none', int x => 'v$x' }; }
''', 'none');
  supported(
    'switch expression on list patterns with rest',
    r'''
String f(List<int> l) => switch (l) { [] => 'empty', [var a] => 'one $a', [var a, ...var rest] => 'many $a ${rest.length}' }; List main() => [f([]), f([5]), f([1, 2, 3])];
''',
    ['empty', 'one 5', 'many 1 2'],
  );
  supported('switch expression on map pattern', r'''
String main() { var m = {'k': 1}; return switch (m) { {'k': var v} => 'has $v', _ => 'no' }; }
''', 'has 1');
  supported('switch expression on record with named fields', r'''
String main() { var r = (x: 1, y: 2); return switch (r) { (x: 0, y: _) => 'x0', (x: var a, y: var b) => 'xy $a$b' }; }
''', 'xy 12');
  supported(
    'switch expression or pattern with constants',
    r'''
String f(int n) => switch (n) { 1 || 2 || 3 => 'low', 4 || 5 => 'mid', _ => 'hi' }; List main() => [f(2), f(5), f(9)];
''',
    ['low', 'mid', 'hi'],
  );
  supported('switch expression as argument and in interpolation', r'''
String main() { var n = 2; return 'is ${switch (n) { 1 => 'one', 2 => 'two', _ => '?' }}'; }
''', 'is two');
  supported('switch expression on object pattern with fields', r'''
class P { final int x; final int y; P(this.x, this.y); } String main() { Object o = P(3, 4); return switch (o) { P(x: 0) => 'on y', P(x: var a, y: var b) => 'p $a $b', _ => '?' }; }
''', 'p 3 4');
  supported('if-case else branch', r'''
String main() { Object o = 'str'; if (o case int i) { return 'int'; } else if (o case String s) { return 'string $s'; } else { return 'other'; } }
''', 'string str');
  supported('if-case guard uses bound variable', r'''
String main() { var l = [3, 4]; if (l case [var a, var b] when a + b == 7) { return 'seven'; } return 'no'; }
''', 'seven');
  supported('if-case or pattern', r'''
String main() { Object o = 2; if (o case 1 || 2) { return 'small'; } return 'big'; }
''', 'small');
  supported('if-case cast and nested list of records', r'''
int main() { var l = [(1, 2), (3, 4)]; if (l case [(var a, _), (_, var d)]) { return a * 10 + d; } return -1; }
''', 14);
  supported('if-case variables not visible in else needs ok', r'''
int main() { Object o = 5; var r = 0; if (o case int i when i > 3) { r = i; } else { r = -1; } return r; }
''', 5);
  supported('if-case on null does not match type pattern', r'''
String main() { Object? o; if (o case int i) { return 'int'; } return 'none'; }
''', 'none');
  supported('switch statement list pattern', r'''
String main() { var l = [1, 2]; switch (l) { case [var a, var b]: return 'two $a$b'; case [var a]: return 'one'; default: return 'other'; } }
''', 'two 12');
  supported('switch statement object pattern in loop', r'''
class S { final int v; S(this.v); } int main() { var t = 0; for (var o in <Object>[S(1), 5, S(3)]) { switch (o) { case S(v: var x): t += x; case int y: t += y * 10; default: } } return t; }
''', 54);
}

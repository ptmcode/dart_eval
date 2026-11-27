import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported('record positional access', r'''
int main() { var r = (1, 2); return r.$1 + r.$2; }
''', 3);
  supported(
    'record three fields access',
    r'''
List main() { var r = (1, 'a', true); return [r.$1, r.$2, r.$3]; }
''',
    [1, 'a', true],
  );
  supported('record named fields access', r'''
int main() { var r = (x: 1, y: 2); return r.x * 10 + r.y; }
''', 12);
  supported(
    'record mixed positional and named',
    r'''
List main() { var r = (1, name: 'a'); return [r.$1, r.name]; }
''',
    [1, 'a'],
  );
  supported('record destructuring declaration', r'''
int main() { var (a, b) = (3, 4); return a * b; }
''', 12);
  supported('record named destructuring', r'''
int main() { var (x: a, y: b) = (x: 5, y: 6); return a - b; }
''', -1);
  supported('record destructuring with final', r'''
int main() { final (a, b) = (1, 2); return a + b; }
''', 3);
  supported('record returned from function', r'''
(int, int) f() => (1, 2);
int main() { var r = f(); return r.$1 + r.$2; }
''', 3);
  supported('record returned and destructured', r'''
(int, String) f() => (7, 'x');
String main() { var (n, s) = f(); return '$n$s'; }
''', '7x');
  gap(
    'record named returned from function',
    r'''
({int a, int b}) f() => (a: 1, b: 2);
int main() { var r = f(); return r.a + r.b; }
''',
    reason:
        'CompileError: Cannot return @record<{a:int,b:int}> (expected: @record<,{a:int,b:int}>) at unknown (file package:example/main.dart)',
  );
  supported('record as function parameter', r'''
int f((int, int) p) => p.$1 * p.$2;
int main() => f((3, 4));
''', 12);
  gap('record equality', r'''
List main() => [(1, 2) == (1, 2), (1, 2) == (2, 1), (1, 'a') == (1, 'a')];
''', reason: 'dart_eval runtime exception: EvalUnknownPropertyException (==)');
  gap('record named equality', r'''
List main() => [(a: 1, b: 2) == (a: 1, b: 2), (a: 1, b: 2) == (b: 2, a: 1), (a: 1) == (a: 2)];
''', reason: 'dart_eval runtime exception: EvalUnknownPropertyException (==)');
  gap('record toString', r'''
String main() => (1, 2).toString();
''', reason: 'Null check operator used on a null value');
  gap('record named toString', r'''
String main() => (a: 1, b: 'x').toString();
''', reason: 'Null check operator used on a null value');
  supported('record in list', r'''
int main() { var l = [(1, 2), (3, 4)]; return l[1].$2; }
''', 4);
  gap('record in map value', r'''
int main() { var m = {'a': (1, 2)}; return m['a']!.$1; }
''', reason: 'dart_eval runtime exception: EvalUnknownPropertyException (==)');
  supported(
    'record in list map',
    r'''
List main() { var l = [(1, 'a'), (2, 'b')]; return l.map((r) => r.$2).toList(); }
''',
    ['a', 'b'],
  );
  supported(
    'record swap via pattern assignment',
    r'''
List main() { var a = 1; var b = 2; (a, b) = (b, a); return [a, b]; }
''',
    [2, 1],
  );
  supported('record nested', r'''
int main() { var r = (1, (2, 3)); return r.$2.$1 + r.$2.$2; }
''', 5);
  supported('record with null field', r'''
bool main() { var r = (null, 1); return r.$1 == null; }
''', true);
  supported('record with list field', r'''
int main() { var r = ([1, 2, 3], 'x'); return r.$1.length; }
''', 3);
  supported('record empty is not allowed single field', r'''
int main() { var r = (5,); return r.$1; }
''', 5);
  supported('record type annotation', r'''
int main() { (int, String) r = (1, 'a'); return r.$1; }
''', 1);
  gap(
    'record named type annotation',
    r'''
String main() { ({String name, int age}) r = (name: 'n', age: 3); return r.name; }
''',
    reason:
        'CompileError: Type mismatch: variable "r is specified as type @record<,{name:String,age:int}>, but is initialized to an incompatible value of type @record<{name',
  );
  supported('record if-case', r'''
int main() { var r = (1, 2); if (r case (var a, var b)) { return a + b; } return 0; }
''', 3);
  supported('record switch statement pattern', r'''
String main() { var r = (1, 2); switch (r) { case (1, var b): return 'one $b'; default: return 'other'; } }
''', 'one 2');
  gap('record hashCode equal for equal records', r'''
bool main() => (1, 2).hashCode == (1, 2).hashCode;
''', reason: 'Null check operator used on a null value');
  wrongResult(
    'record in set dedupes',
    r'''
int main() { var s = {(1, 2), (1, 2), (2, 1)}; return s.length; }
''',
    dartResult: 2,
    actual: 3,
  );
  gap(
    'record destructure in for-in',
    r'''
int main() { var s = 0; for (var (a, b) in [(1, 2), (3, 4)]) { s += a * b; } return s; }
''',
    reason:
        'LateInitializationError: Local \'loopVariable\' has not been initialized.',
  );
  gap(
    'record destructure in for-in over map entries pairs',
    r'''
int main() { var s = 0; for (var (k, v) in [('a', 1), ('b', 2)]) { s += v; } return s; }
''',
    reason:
        'LateInitializationError: Local \'loopVariable\' has not been initialized.',
  );
  gap(
    'record destructure from list pairs via variable',
    r'''
int main() { var l = [(1, 2), (3, 4)]; var t = 0; for (var p in l) { var (a, b) = p; t += a + b; } return t; }
''',
    reason:
        'CompileError: Cannot box @record<int,int> at unknown (file package:example/main.dart)',
  );
  supported('record field mutation of containers', r'''
int main() { var r = ([1], 2); r.$1.add(5); return r.$1.length; }
''', 2);
  gap('record of records equality', r'''
bool main() => (1, (2, 3)) == (1, (2, 3));
''', reason: 'dart_eval runtime exception: EvalUnknownPropertyException (==)');
  gap(
    'record function returning multiple values and swap',
    r'''
(int, int) minMax(List<int> l) { var mn = l.first, mx = l.first; for (var x in l) { if (x < mn) mn = x; if (x > mx) mx = x; } return (mn, mx); }
List main() { var (a, b) = minMax([3, 1, 4, 1, 5]); return [a, b]; }
''',
    reason:
        'CompileError: Cannot return @record<dynamic,dynamic> (expected: @record<int,int>) at unknown (file package:example/main.dart)',
  );
}

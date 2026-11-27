import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported('try catch catches throw', r'''
String main() { try { throw 'x'; } catch (e) { return 'caught $e'; } }
''', 'caught x');
  supported('try catch no throw', r'''
String main() { try { return 'ok'; } catch (e) { return 'caught'; } }
''', 'ok');
  supported('try catch exception object', r'''
String main() { try { throw Exception('boom'); } catch (e) { return e.toString(); } }
''', 'Exception: boom');
  supported('try catch with stack trace', r'''
bool main() { try { throw 'x'; } catch (e, st) { return st != null; } }
''', true);
  supported('on type catch matches', r'''
String main() { try { throw FormatException('f'); } on FormatException { return 'fmt'; } }
''', 'fmt');
  gap(
    'on type catch with variable',
    r'''
String main() { try { throw FormatException('msg'); } on FormatException catch (e) { return e.message; } }
''',
    reason: 'dart_eval runtime exception: UnimplementedError: \$Object.message',
  );
  supported('on type catch skips non matching', r'''
String main() { try { throw StateError('s'); } on FormatException { return 'fmt'; } on StateError { return 'state'; } }
''', 'state');
  supported('on Exception catches Exception', r'''
String main() { try { throw Exception('x'); } on Exception { return 'exc'; } }
''', 'exc');
  supported('on Object catches anything', r'''
String main() { try { throw 5; } on Object catch (e) { return 'obj $e'; } }
''', 'obj 5');
  supported('on int catches thrown int', r'''
String main() { try { throw 5; } on int catch (e) { return 'int $e'; } }
''', 'int 5');
  supported('on String catches thrown string', r'''
String main() { try { throw 'abc'; } on String catch (e) { return 'str $e'; } }
''', 'str abc');
  supported('catch order first match wins', r'''
String main() { try { throw FormatException('x'); } on Exception { return 'exception'; } on FormatException { return 'format'; } }
''', 'exception');
  supported(
    'finally runs after success',
    r'''
List main() { var log = []; try { log.add('try'); } finally { log.add('finally'); } return log; }
''',
    ['try', 'finally'],
  );
  supported(
    'finally runs after catch',
    r'''
List main() { var log = []; try { throw 'x'; } catch (e) { log.add('catch'); } finally { log.add('finally'); } return log; }
''',
    ['catch', 'finally'],
  );
  supported(
    'finally ordering try catch finally',
    r'''
List main() { var log = []; try { log.add(1); throw 'x'; log.add(2); } catch (e) { log.add(3); } finally { log.add(4); } log.add(5); return log; }
''',
    [1, 3, 4, 5],
  );
  supported(
    'finally runs on return in try',
    r'''
List main() { var log = []; int f() { try { return 1; } finally { log.add('fin'); } } var r = f(); return [r, log]; }
''',
    [
      1,
      ['fin'],
    ],
  );
  supported('finally return overrides', r'''
int main() { int f() { try { return 1; } finally { return 2; } } return f(); }
''', 2);
  supported(
    'finally runs when exception propagates',
    r'''
List main() { var log = []; try { try { throw 'x'; } finally { log.add('inner'); } } catch (e) { log.add('outer'); } return log; }
''',
    ['inner', 'outer'],
  );
  supported('rethrow preserves error', r'''
String main() { try { try { throw 'orig'; } catch (e) { rethrow; } } catch (e) { return 'outer $e'; } }
''', 'outer orig');
  supported(
    'rethrow after logging',
    r'''
List main() { var log = []; try { try { throw 'e'; } catch (e) { log.add('inner'); rethrow; } } catch (e) { log.add('outer'); } return log; }
''',
    ['inner', 'outer'],
  );
  supported('throw in catch caught outside', r'''
String main() { try { try { throw 'a'; } catch (e) { throw 'b'; } } catch (e) { return e.toString(); } }
''', 'b');
  supported('throw in finally replaces', r'''
String main() { try { try { throw 'a'; } finally { throw 'b'; } } catch (e) { return e.toString(); } }
''', 'b');
  supported('nested try catch', r'''
String main() { try { try { throw 'in'; } catch (e) { return 'inner $e'; } } catch (e) { return 'outer'; } }
''', 'inner in');
  supported('custom exception class', r'''
class MyEx implements Exception { final String m; MyEx(this.m); }
String main() { try { throw MyEx('hi'); } on MyEx catch (e) { return e.m; } }
''', 'hi');
  supported('custom exception class caught as Exception', r'''
class MyEx implements Exception { final String m; MyEx(this.m); }
bool main() { try { throw MyEx('hi'); } on Exception catch (e) { return e is MyEx; } }
''', true);
  supported('custom exception hierarchy', r'''
class Base implements Exception { Base(); }
class Derived extends Base { Derived(); }
String main() { try { throw Derived(); } on Base { return 'base'; } }
''', 'base');
  gap(
    'custom error class extends Error',
    r'''
class MyErr extends Error { final int code; MyErr(this.code); }
int main() { try { throw MyErr(7); } on MyErr catch (e) { return e.code; } return 0; }
''',
    reason:
        'CompileError: Bridge class Error is a wrapper, not a bridge, so you can\'t extend it at unknown (file package:example/main.dart)',
  );
  supported('custom exception toString', r'''
class MyEx implements Exception { String toString() => 'MyEx!'; }
String main() { try { throw MyEx(); } catch (e) { return e.toString(); } }
''', 'MyEx!');
  supported('custom exception in function propagates', r'''
class MyEx implements Exception { final int v; MyEx(this.v); }
void f() { throw MyEx(3); }
int main() { try { f(); } on MyEx catch (e) { return e.v; } return 0; }
''', 3);
  supported('custom exception thrown from deep call', r'''
class MyEx implements Exception { MyEx(); }
void a() { b(); }
void b() { c(); }
void c() { throw MyEx(); }
String main() { try { a(); } on MyEx { return 'deep'; } return 'none'; }
''', 'deep');
  supported('catch FormatException from int.parse', r'''
String main() { try { int.parse('abc'); } on FormatException { return 'fmt'; } return 'none'; }
''', 'fmt');
  supported('catch RangeError from list index', r'''
String main() { try { [1][5]; } on RangeError { return 'range'; } return 'none'; }
''', 'range');
  supported('catch StateError from empty first', r'''
String main() { try { <int>[].first; } on StateError { return 'state'; } return 'none'; }
''', 'state');
  supported('catch ArgumentError', r'''
String main() { try { throw ArgumentError('bad'); } on ArgumentError catch (e) { return 'arg'; } }
''', 'arg');
  gap(
    'ArgumentError message',
    r'''
String main() { try { throw ArgumentError('bad'); } on ArgumentError catch (e) { return e.message; } return 'none'; }
''',
    reason:
        'CompileError: Cannot return Object (expected: String) at unknown (file package:example/main.dart)',
  );
  supported('catch UnsupportedError', r'''
String main() { try { throw UnsupportedError('u'); } on UnsupportedError { return 'uns'; } }
''', 'uns');
  supported('catch StateError message', r'''
String main() { try { throw StateError('st'); } on StateError catch (e) { return e.message; } return 'none'; }
''', 'st');
  gap(
    'catch TypeError from bad cast',
    r'''
String main() { try { Object o = 1; var s = o as String; return s; } on TypeError { return 'type'; } }
''',
    reason:
        'dart_eval runtime exception: type \'String\' is not a subtype of type \'\$Value\' in type cast',
  );
  supported('catch divide by zero', r'''
String main() { try { var z = 0; return (5 ~/ z).toString(); } catch (e) { return 'div'; } }
''', 'div');
  supported('catch null check', r'''
String main() { try { int? a; return (a!).toString(); } catch (e) { return 'null'; } }
''', 'null');
  gap('catch noSuchMethod on null', r'''
String main() { try { dynamic a; a.foo(); return 'no'; } catch (e) { return 'nsm'; } }
''', reason: 'Null check operator used on a null value');
  supported('throw null-able value is not allowed use Exception', r'''
String main() { try { throw Exception(); } catch (e) { return 'ok'; } }
''', 'ok');
  supported('exception message toString contains text', r'''
bool main() { try { throw Exception('details'); } catch (e) { return e.toString().contains('details'); } }
''', true);
  gap(
    'exception in loop continues after catch',
    r'''
int main() { var ok = 0; for (var i = 0; i < 5; i++) { try { if (i == 2) throw 'x'; ok++; } catch (e) {} } return ok; }
''',
    reason:
        'dart_eval runtime exception: type \'\$int\' is not a subtype of type \'num\' in type cast',
  );
  supported('exception in closure', r'''
String main() { var f = () { throw 'c'; }; try { f(); } catch (e) { return e.toString(); } return 'none'; }
''', 'c');
  supported('exception in constructor', r'''
class A { A() { throw 'ctor'; } }
String main() { try { A(); } catch (e) { return e.toString(); } return 'none'; }
''', 'ctor');
  supported('exception in getter', r'''
class A { int get v { throw 'g'; } }
String main() { try { A().v; } catch (e) { return e.toString(); } return 'none'; }
''', 'g');
  supported('exception in static initializer call', r'''
int boom() { throw 'init'; }
String main() { try { boom(); } catch (e) { return e.toString(); } return 'none'; }
''', 'init');
  supported('try in loop with break in catch', r'''
int main() { var i = 0; for (; i < 10; i++) { try { if (i == 3) throw 'x'; } catch (e) { break; } } return i; }
''', 3);
  supported('return value from catch', r'''
int main() { try { throw 'x'; } catch (e) { return 5; } }
''', 5);
  supported('return in try with catch not triggered', r'''
int main() { try { return 1; } catch (e) { return 2; } }
''', 1);
  supported(
    'error type checks',
    r'''
List main() { try { throw StateError('s'); } catch (e) { return [e is StateError, e is Error, e is Exception]; } }
''',
    [true, true, false],
  );
  supported(
    'exception type checks',
    r'''
List main() { try { throw FormatException('s'); } catch (e) { return [e is FormatException, e is Exception, e is Error]; } }
''',
    [true, true, false],
  );
  supportedThrows('uncaught error surfaces as throw to host', r'''
void main() { throw Exception('uncaught'); }
''');
  supportedThrows('uncaught custom exception surfaces to host', r'''
class MyEx implements Exception {}
void main() { throw MyEx(); }
''');
  supportedThrows('uncaught thrown string surfaces to host', r'''
void main() { throw 'plain'; }
''');
  supportedThrows('uncaught error from nested call surfaces to host', r'''
void a() { throw StateError('deep'); }
void main() { a(); }
''');
  supportedThrows('uncaught after finally still throws', r'''
void main() { try { throw 'x'; } finally { } }
''');
  supported('assert inside try', r'''
String main() { try { assert(true); return 'ok'; } catch (e) { return 'bad'; } }
''', 'ok');
  supported('catch clause variable shadow', r'''
String main() { var e = 'outer'; try { throw 'inner'; } catch (e) { return e.toString(); } }
''', 'inner');
  supported('exception thrown through map callback', r'''
String main() { try { [1, 2].map((x) { if (x == 2) throw 'in map'; return x; }).toList(); } catch (e) { return e.toString(); } return 'none'; }
''', 'in map');
  supported('exception thrown through forEach callback', r'''
String main() { try { [1, 2].forEach((x) { if (x == 2) throw 'in forEach'; }); } catch (e) { return e.toString(); } return 'none'; }
''', 'in forEach');
  supported('exception thrown through sort comparator', r'''
String main() { try { [2, 1].sort((a, b) { throw 'cmp'; }); } catch (e) { return e.toString(); } return 'none'; }
''', 'cmp');
  supported(
    'finally with continue-like flow in loop',
    r'''
List main() { var log = []; for (var i = 0; i < 2; i++) { try { log.add('t$i'); } finally { log.add('f$i'); } } return log; }
''',
    ['t0', 'f0', 't1', 'f1'],
  );
  // Reclassified, not weakened: it used to throw (gap). It now runs, but a
  // `break` out of a try-with-finally does not leave the loop.
  wrongResult(
    'finally runs on break',
    r'''
List main() { var log = []; for (var i = 0; i < 3; i++) { try { if (i == 1) break; } finally { log.add('f$i'); } } return log; }
''',
    dartResult: ['f0', 'f1'],
    actual: ['f0', 'f1', 'f2'],
  );
  supported(
    'multiple catch same try different thrown values',
    r'''
List main() { var r = []; for (var v in [1, 'a', 2.5]) { try { throw v; } on int { r.add('i'); } on String { r.add('s'); } catch (e) { r.add('o'); } } return r; }
''',
    ['i', 's', 'o'],
  );
}

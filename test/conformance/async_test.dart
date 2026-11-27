import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported('async function returns value', r'''
Future<int> f() async => 5;
Future<int> main() async => await f();
''', 5);
  supported('async main with await Future.value', r'''
Future main() async { var v = await Future.value(7); return v; }
''', 7);
  gap(
    'await non-future value',
    r'''
Future main() async { var v = await 3; return v; }
''',
    reason:
        'CompileError: Cannot await something that isn\'t a Future at unknown (file package:example/main.dart)',
  );
  supported('Future.delayed result', r'''
Future main() async { var v = await Future.delayed(Duration(milliseconds: 1), () => 9); return v; }
''', 9);
  supported('Future.delayed without callback', r'''
Future main() async { await Future.delayed(Duration(milliseconds: 1)); return 1; }
''', 1);
  supported('async chain of awaits', r'''
Future<int> a() async => 1;
Future<int> b() async => await a() + 1;
Future<int> c() async => await b() + 1;
Future main() async => await c();
''', 3);
  supported('async function not awaited returns future', r'''
Future<int> f() async => 5;
Future main() async { var fut = f(); var v = await fut; return v; }
''', 5);
  supported(
    'Future.wait list results',
    r'''
Future main() async { var r = await Future.wait([Future.value(1), Future.value(2), Future.delayed(Duration(milliseconds: 1), () => 3)]); return r; }
''',
    [1, 2, 3],
  );
  supported('Future.wait empty', r'''
Future main() async { var r = await Future.wait(<Future<int>>[]); return r; }
''', []);
  supported(
    'Future.wait single',
    r'''
Future main() async { var r = await Future.wait([Future.value(1)]); return r; }
''',
    [1],
  );
  supported('await in for loop', r'''
Future main() async { var s = 0; for (var i = 0; i < 4; i++) { s += await Future.value(i); } return s; }
''', 6);
  supported('await in while loop', r'''
Future main() async { var i = 0; while (i < 3) { i += await Future.value(1); } return i; }
''', 3);
  supported('await in for-in loop', r'''
Future main() async { var s = 0; for (var x in [1, 2, 3]) { s += await Future.value(x); } return s; }
''', 6);
  supported('await in condition', r'''
Future main() async { if (await Future.value(true)) { return 1; } return 0; }
''', 1);
  supported('await in expression', r'''
Future main() async { return await Future.value(2) * await Future.value(3); }
''', 6);
  supported('await in string interpolation', r'''
Future main() async { return 'v=${await Future.value(4)}'; }
''', 'v=4');
  supported('try catch around await throwing', r'''
Future<int> bad() async { throw Exception('x'); }
Future main() async { try { await bad(); return 'ok'; } catch (e) { return 'caught'; } }
''', 'caught');
  supported('try catch around await synchronous throw', r'''
Future<int> bad() async { throw 'boom'; }
Future main() async { try { await bad(); } catch (e) { return e; } return 'none'; }
''', 'boom');
  // Reclassified, not weakened: this used to throw (gap); it now runs but the
  // finally block fires when the await suspends the function instead of when
  // the try body completes, so the order is still wrong.
  wrongResult(
    'try finally around await',
    r'''
Future main() async { var log = []; try { log.add(await Future.value(1)); } finally { log.add(2); } return log; }
''',
    dartResult: [1, 2],
    actual: [2, 1],
  );
  supported('await after catch continues', r'''
Future<int> bad() async { throw 'x'; }
Future main() async { try { await bad(); } catch (e) {} return await Future.value(5); }
''', 5);
  supportedThrows('uncaught async error surfaces', r'''
Future<int> bad() async { throw StateError('x'); }
Future main() async { return await bad(); }
''');
  supported('async closure', r'''
Future main() async { var f = () async => 5; return await f(); }
''', 5);
  supported('async closure with block', r'''
Future main() async { var f = (int x) async { return x * 2; }; return await f(4); }
''', 8);
  supported(
    'async closure in list map',
    r'''
Future main() async { var fs = [1, 2, 3].map((x) async => x * 2).toList(); return await Future.wait(fs); }
''',
    [2, 4, 6],
  );
  supported('async method in class', r'''
class A { Future<int> get() async => 3; }
Future main() async => await A().get();
''', 3);
  supported('async method uses field', r'''
class A { int v = 4; Future<int> get() async { await Future.value(0); return v; } }
Future main() async => await A().get();
''', 4);
  supported('async static method', r'''
class A { static Future<int> make() async => 8; }
Future main() async => await A.make();
''', 8);
  supported('then callback', r'''
Future main() async { var v = await Future.value(2).then((x) => x * 5); return v; }
''', 10);
  supported('then chain', r'''
Future main() async { return await Future.value(1).then((x) => x + 1).then((x) => x * 10); }
''', 20);
  supported('then returns future flattened', r'''
Future main() async { return await Future.value(1).then((x) => Future.value(x + 100)); }
''', 101);
  supported('catchError', r'''
Future main() async { return await Future<int>.error('e').catchError((e) => 7); }
''', 7);
  supported(
    'whenComplete',
    r'''
Future main() async { var log = []; await Future.value(1).whenComplete(() { log.add('done'); }); return log; }
''',
    ['done'],
  );
  gap(
    'Future.error caught',
    r'''
Future main() async { try { await Future.error('bad'); } catch (e) { return e; } return 'none'; }
''',
    reason:
        'CompileError: Cannot find static method Future.error at unknown (file package:example/main.dart)',
  );
  supported('Future.sync', r'''
Future main() async { return await Future.sync(() => 3); }
''', 3);
  gap(
    'microtask ordering sync before async',
    r'''
Future main() async { var log = []; Future(() { log.add('future'); }); log.add('sync'); await Future.delayed(Duration(milliseconds: 5)); return log; }
''',
    reason:
        'CompileError: Class "Future" does not have a default constructor at "Future(() {log.add(\'..." (file package:example/main.dart)',
  );
  supported('async function returning future', r'''
Future<int> inner() async => 1;
Future<int> outer() async { return inner(); }
Future main() async => await outer();
''', 1);
  supported('async void function side effect', r'''
int c = 0;
Future<void> inc() async { c++; }
Future main() async { await inc(); await inc(); return c; }
''', 2);
  supported('async with recursion', r'''
Future<int> fact(int n) async { if (n <= 1) return 1; return n * await fact(n - 1); }
Future main() async => await fact(5);
''', 120);
  supported(
    'async early return',
    r'''
Future<String> f(bool b) async { if (b) return 'early'; await Future.value(0); return 'late'; }
Future main() async => [await f(true), await f(false)];
''',
    ['early', 'late'],
  );
  supported('async sequential vs parallel', r'''
Future main() async { var a = Future.delayed(Duration(milliseconds: 2), () => 1); var b = Future.delayed(Duration(milliseconds: 2), () => 2); return (await a) + (await b); }
''', 3);
  gap(
    'Future completer',
    r'''
import 'dart:async';
Future main() async { var c = Completer<int>(); c.complete(5); return await c.future; }
''',
    reason:
        'dart_eval runtime exception: type \'_\$Completer_future\' is not a subtype of type \'\$Future<dynamic>\' in type cast',
  );
  gap(
    'Completer complete later',
    r'''
import 'dart:async';
Future main() async { var c = Completer<int>(); Future.delayed(Duration(milliseconds: 1), () { c.complete(6); }); return await c.future; }
''',
    reason:
        'dart_eval runtime exception: type \'_\$Completer_future\' is not a subtype of type \'\$Future<dynamic>\' in type cast',
  );
  gap(
    'Stream fromIterable await for',
    r'''
import 'dart:async';
Future main() async { var s = 0; await for (var x in Stream.fromIterable([1, 2, 3])) { s += x; } return s; }
''',
    reason:
        'dart_eval runtime exception: UnimplementedError: Tried to invoke a nonexistent external function; did you forget to add it with registerBridgeFunc()?',
  );
  gap(
    'Stream toList',
    r'''
import 'dart:async';
Future main() async => await Stream.fromIterable([1, 2]).toList();
''',
    reason:
        'dart_eval runtime exception: UnimplementedError: Tried to invoke a nonexistent external function; did you forget to add it with registerBridgeFunc()?',
  );
  gap(
    'Timer fires',
    r'''
import 'dart:async';
Future main() async { var done = false; Timer(Duration(milliseconds: 1), () { done = true; }); await Future.delayed(Duration(milliseconds: 10)); return done; }
''',
    reason:
        'dart_eval runtime exception: type \'Duration\' is not a subtype of type \'int\' in type cast',
  );
  supported('Future timeout', r'''
Future main() async { try { await Future.delayed(Duration(milliseconds: 50)).timeout(Duration(milliseconds: 1)); return 'no'; } catch (e) { return 'timeout'; } }
''', 'timeout');
  supported('future value int type check', r'''
Future main() async { var v = await Future.value(1); return v is int; }
''', true);
  supported('async catch typed', r'''
Future<int> bad() async { throw FormatException('f'); }
Future main() async { try { await bad(); } on FormatException { return 'fmt'; } catch (e) { return 'other'; } return 'none'; }
''', 'fmt');
  gap(
    'async nested try',
    r'''
Future main() async { try { try { await Future.error('inner'); } catch (e) { throw 'outer'; } } catch (e) { return e; } return 'none'; }
''',
    reason:
        'CompileError: Cannot find static method Future.error at unknown (file package:example/main.dart)',
  );
  gap(
    'async rethrow',
    r'''
Future main() async { try { try { await Future.error('x'); } catch (e) { rethrow; } } catch (e) { return 'got $e'; } return 'none'; }
''',
    reason:
        'CompileError: Cannot find static method Future.error at unknown (file package:example/main.dart)',
  );
  supported('await in for loop with async helper', r'''
Future<int> v(int x) async => x;
Future main() async { var s = 0; for (var i = 0; i < 4; i++) { s += await v(i); } return s; }
''', 6);
  supported('await in while loop with async helper', r'''
Future<int> v(int x) async => x;
Future main() async { var i = 0; while (i < 3) { i += await v(1); } return i; }
''', 3);
  supported('await in for-in loop with async helper', r'''
Future<int> v(int x) async => x;
Future main() async { var s = 0; for (var x in [1, 2, 3]) { s += await v(x); } return s; }
''', 6);
  supported('await in condition with async helper', r'''
Future<bool> t() async => true;
Future main() async { if (await t()) { return 1; } return 0; }
''', 1);
  supported('await in expression with async helper', r'''
Future<int> v(int x) async => x;
Future main() async { return await v(2) * await v(3); }
''', 6);
  supported('await in string interpolation with async helper', r'''
Future<int> v(int x) async => x;
Future main() async { return 'v=${await v(4)}'; }
''', 'v=4');
  hangs('try finally around await with async helper', r'''
Future<int> v(int x) async => x;
Future main() async { var log = []; try { log.add(await v(1)); } finally { log.add(2); } return log; }
''');
  supported('await after catch continues with async helper', r'''
Future<int> bad() async { throw 'x'; }
Future<int> v(int x) async => x;
Future main() async { try { await bad(); } catch (e) {} return await v(5); }
''', 5);
  supported(
    'async early return with helper',
    r'''
Future<String> f(bool b) async { if (b) return 'early'; await Future.delayed(Duration(milliseconds: 1)); return 'late'; }
Future main() async => [await f(true), await f(false)];
''',
    ['early', 'late'],
  );
  supported('async await returns value type', r'''
Future<int> v() async => 1;
Future main() async { var x = await v(); return x is int; }
''', true);
  supported('async nested try with async helper', r'''
Future<int> bad() async { throw 'inner'; }
Future main() async { try { try { await bad(); } catch (e) { throw 'outer'; } } catch (e) { return e.toString(); } return 'none'; }
''', 'outer');
  supported('async rethrow with async helper', r'''
Future<int> bad() async { throw 'x'; }
Future main() async { try { try { await bad(); } catch (e) { rethrow; } } catch (e) { return 'got $e'; } return 'none'; }
''', 'got x');
  supported('async parallel starts with async helper', r'''
Future<int> v(int x) async => x;
Future main() async { var a = v(1); var b = v(2); return (await a) + (await b); }
''', 3);
  supported('await Future.delayed value discarded', r'''
Future main() async { await Future.delayed(Duration(milliseconds: 1)); await Future.delayed(Duration(milliseconds: 1)); return 'done'; }
''', 'done');
  // `log.add(n)` after an await does not reach the top-level list the caller
  // returns (same list-copy problem as 'list param is shared reference').
  supported(
    'sequential async calls order',
    r'''
List log = [];
Future<void> step(int n) async { await Future.delayed(Duration(milliseconds: 1)); log.add(n); }
Future main() async { await step(1); await step(2); await step(3); return log; }
''',
    [1, 2, 3],
  );
  supported('async throws from nested async', r'''
Future<int> a() async { throw StateError('deep'); }
Future<int> b() async => await a();
Future main() async { try { await b(); } on StateError { return 'state'; } return 'none'; }
''', 'state');
}

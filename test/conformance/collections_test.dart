import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported(
    'list literal',
    r'''
List main() => [1, 2, 3];
''',
    [1, 2, 3],
  );
  supported('empty list literal', r'''
List main() => [];
''', []);
  supported(
    'single element list',
    r'''
List main() => [7];
''',
    [7],
  );
  supported(
    'list of strings',
    r'''
List main() => ['a', 'b'];
''',
    ['a', 'b'],
  );
  supported(
    'nested list',
    r'''
List main() => [[1, 2], [3], []];
''',
    [
      [1, 2],
      [3],
      [],
    ],
  );
  supported(
    'list of mixed types',
    r'''
List main() => [1, 'a', 2.5, true, null];
''',
    [1, 'a', 2.5, true, null],
  );
  supported(
    'map literal',
    r'''
Map main() => {'a': 1, 'b': 2};
''',
    {'a': 1, 'b': 2},
  );
  supported('empty map literal typed', r'''
Map main() { Map<String, int> m = {}; return m; }
''', {});
  supported(
    'nested map',
    r'''
Map main() => {'a': {'b': 1}, 'c': [1, 2]};
''',
    {
      'a': {'b': 1},
      'c': [1, 2],
    },
  );
  supported(
    'map with int keys',
    r'''
Map main() => {1: 'a', 2: 'b'};
''',
    {1: 'a', 2: 'b'},
  );
  supported(
    'set literal',
    r'''
Set main() => {1, 2, 3};
''',
    {1, 2, 3},
  );
  supported(
    'set literal duplicates collapse',
    r'''
Set main() => {1, 2, 2, 1};
''',
    {1, 2},
  );
  supported('empty typed set', r'''
Set main() => <int>{};
''', <Object?>{});
  supported(
    'spread list',
    r'''
List main() { var a = [1, 2]; return [0, ...a, 3]; }
''',
    [0, 1, 2, 3],
  );
  supported(
    'spread empty list',
    r'''
List main() { var a = <int>[]; return [...a, 1]; }
''',
    [1],
  );
  supported(
    'spread multiple',
    r'''
List main() { var a = [1]; var b = [2]; return [...a, ...b, ...a]; }
''',
    [1, 2, 1],
  );
  gap(
    'null-aware spread null',
    r'''
List main() { List<int>? a; return [1, ...?a, 2]; }
''',
    reason:
        'dart_eval runtime exception: type \'\$null\' is not a subtype of type \'Iterable<dynamic>\' in type cast',
  );
  supported(
    'null-aware spread value',
    r'''
List main() { List<int>? a = [5]; return [1, ...?a, 2]; }
''',
    [1, 5, 2],
  );
  gap(
    'spread set into list',
    r'''
List main() { var s = {1, 2}; return [...s]; }
''',
    reason:
        'dart_eval runtime exception: type \'\$Set<\$Value>\' is not a subtype of type \'List<dynamic>\' in type cast',
  );
  gap(
    'spread map into map',
    r'''
Map main() { var a = {'x': 1}; return {...a, 'y': 2}; }
''',
    reason:
        'CompileError: Unknown set or map collection element SpreadElementImpl at unknown (file package:example/main.dart)',
  );
  gap(
    'spread into set',
    r'''
Set main() { var a = [1, 2]; return {...a, 3}; }
''',
    reason:
        'CompileError: Unknown set or map collection element SpreadElementImpl at unknown (file package:example/main.dart)',
  );
  supported(
    'collection if true',
    r'''
List main() { var f = true; return [1, if (f) 2, 3]; }
''',
    [1, 2, 3],
  );
  supported(
    'collection if false',
    r'''
List main() { var f = false; return [1, if (f) 2, 3]; }
''',
    [1, 3],
  );
  supported(
    'collection if else',
    r'''
List main() { var f = false; return [if (f) 1 else 2]; }
''',
    [2],
  );
  gap(
    'collection if in map',
    r'''
Map main() { var f = true; return {'a': 1, if (f) 'b': 2}; }
''',
    reason:
        'CompileError: Unknown set or map collection element IfElementImpl at unknown (file package:example/main.dart)',
  );
  gap(
    'collection if in set',
    r'''
Set main() { return {1, if (false) 2, 3}; }
''',
    reason:
        'CompileError: Unknown set or map collection element IfElementImpl at unknown (file package:example/main.dart)',
  );
  supported(
    'collection for',
    r'''
List main() { return [for (var i = 0; i < 4; i++) i * i]; }
''',
    [0, 1, 4, 9],
  );
  supported(
    'collection for-in',
    r'''
List main() { var l = [1, 2, 3]; return [for (var x in l) x + 1]; }
''',
    [2, 3, 4],
  );
  supported(
    'collection for with if',
    r'''
List main() { return [for (var i = 0; i < 6; i++) if (i.isEven) i]; }
''',
    [0, 2, 4],
  );
  gap(
    'collection for in map',
    r'''
Map main() { return {for (var i = 1; i < 4; i++) 'k$i': i}; }
''',
    reason:
        'CompileError: Unknown set or map collection element ForElementImpl at unknown (file package:example/main.dart)',
  );
  gap(
    'collection for in set',
    r'''
Set main() { return {for (var i = 0; i < 3; i++) i % 2}; }
''',
    reason:
        'CompileError: Unknown set or map collection element ForElementImpl at unknown (file package:example/main.dart)',
  );
  supported(
    'nested collection for',
    r'''
List main() { return [for (var i = 0; i < 2; i++) for (var j = 0; j < 2; j++) i * 10 + j]; }
''',
    [0, 1, 10, 11],
  );
  supported('list index read', r'''
int main() { var l = [10, 20, 30]; return l[1]; }
''', 20);
  supported(
    'list index write',
    r'''
List main() { var l = [1, 2, 3]; l[0] = 9; return l; }
''',
    [9, 2, 3],
  );
  supportedThrows('list index negative throws', r'''
int main() { var l = [1]; return l[-1]; }
''');
  supportedThrows('list index out of range throws', r'''
int main() { var l = [1, 2]; return l[2]; }
''');
  supported(
    'list add',
    r'''
List main() { var l = [1]; l.add(2); return l; }
''',
    [1, 2],
  );
  supported(
    'list addAll',
    r'''
List main() { var l = [1]; l.addAll([2, 3]); return l; }
''',
    [1, 2, 3],
  );
  supported(
    'list insert',
    r'''
List main() { var l = [1, 3]; l.insert(1, 2); return l; }
''',
    [1, 2, 3],
  );
  supported(
    'list insert at end',
    r'''
List main() { var l = [1]; l.insert(1, 2); return l; }
''',
    [1, 2],
  );
  supportedThrows('list insert out of range throws', r'''
List main() { var l = [1]; l.insert(5, 2); return l; }
''');
  supported(
    'list remove value',
    r'''
List main() { var l = [1, 2, 3]; var r = l.remove(2); return [l, r]; }
''',
    [
      [1, 3],
      true,
    ],
  );
  supported(
    'list remove missing value',
    r'''
List main() { var l = [1, 2, 3]; var r = l.remove(9); return [l, r]; }
''',
    [
      [1, 2, 3],
      false,
    ],
  );
  supported(
    'list removeAt',
    r'''
List main() { var l = [1, 2, 3]; var r = l.removeAt(0); return [l, r]; }
''',
    [
      [2, 3],
      1,
    ],
  );
  supported(
    'list removeLast',
    r'''
List main() { var l = [1, 2, 3]; var r = l.removeLast(); return [l, r]; }
''',
    [
      [1, 2],
      3,
    ],
  );
  supportedThrows('list removeLast on empty throws', r'''
int main() { var l = <int>[]; return l.removeLast(); }
''');
  supported(
    'list removeWhere',
    r'''
List main() { var l = [1, 2, 3, 4]; l.removeWhere((x) => x.isEven); return l; }
''',
    [1, 3],
  );
  supported(
    'list retainWhere',
    r'''
List main() { var l = [1, 2, 3, 4]; l.retainWhere((x) => x > 2); return l; }
''',
    [3, 4],
  );
  supported('list clear', r'''
List main() { var l = [1, 2]; l.clear(); return l; }
''', []);
  supported(
    'list length',
    r'''
List main() => [[].length, [1].length, [1, 2, 3].length];
''',
    [0, 1, 3],
  );
  supported(
    'list isEmpty isNotEmpty',
    r'''
List main() => [[].isEmpty, [1].isEmpty, [].isNotEmpty, [1].isNotEmpty];
''',
    [true, false, false, true],
  );
  supported(
    'list first last',
    r'''
List main() { var l = [1, 2, 3]; return [l.first, l.last]; }
''',
    [1, 3],
  );
  supported(
    'list first on single',
    r'''
List main() { var l = [9]; return [l.first, l.last]; }
''',
    [9, 9],
  );
  supportedThrows('list first on empty throws', r'''
int main() { var l = <int>[]; return l.first; }
''');
  supportedThrows('list last on empty throws', r'''
int main() { var l = <int>[]; return l.last; }
''');
  supported('list single', r'''
int main() => [4].single;
''', 4);
  supportedThrows('list single on many throws', r'''
int main() => [1, 2].single;
''');
  supported(
    'list map',
    r'''
List main() => [1, 2, 3].map((x) => x * 2).toList();
''',
    [2, 4, 6],
  );
  supported('list map empty', r'''
List main() => <int>[].map((x) => x * 2).toList();
''', []);
  supported(
    'list where',
    r'''
List main() => [1, 2, 3, 4].where((x) => x.isEven).toList();
''',
    [2, 4],
  );
  supported('list where none match', r'''
List main() => [1, 3].where((x) => x.isEven).toList();
''', []);
  supported('list fold', r'''
int main() => [1, 2, 3].fold(0, (a, b) => a + b);
''', 6);
  supported('list fold empty', r'''
int main() => <int>[].fold(10, (a, b) => a + b);
''', 10);
  supported('list fold to string', r'''
String main() => [1, 2, 3].fold('', (a, b) => a + b.toString());
''', '123');
  supported('list reduce', r'''
int main() => [1, 2, 3, 4].reduce((a, b) => a * b);
''', 24);
  supported('list reduce single', r'''
int main() => [5].reduce((a, b) => a + b);
''', 5);
  supportedThrows('list reduce empty throws', r'''
int main() => <int>[].reduce((a, b) => a + b);
''');
  supported(
    'list any',
    r'''
List main() => [[1, 2].any((x) => x > 1), [1, 2].any((x) => x > 5), <int>[].any((x) => true)];
''',
    [true, false, false],
  );
  supported(
    'list every',
    r'''
List main() => [[1, 2].every((x) => x > 0), [1, 2].every((x) => x > 1), <int>[].every((x) => false)];
''',
    [true, false, true],
  );
  supported('list firstWhere', r'''
int main() => [1, 2, 3].firstWhere((x) => x > 1);
''', 2);
  supported('list firstWhere orElse', r'''
int main() => [1, 2, 3].firstWhere((x) => x > 5, orElse: () => -1);
''', -1);
  supportedThrows('list firstWhere no match throws', r'''
int main() => [1, 2, 3].firstWhere((x) => x > 5);
''');
  supported('list lastWhere', r'''
int main() => [1, 2, 3, 4].lastWhere((x) => x < 4);
''', 3);
  supported('list singleWhere', r'''
int main() => [1, 2, 3].singleWhere((x) => x == 2);
''', 2);
  supported(
    'list contains',
    r'''
List main() => [[1, 2].contains(2), [1, 2].contains(3), <int>[].contains(1)];
''',
    [true, false, false],
  );
  supported(
    'list indexOf',
    r'''
List main() => [[1, 2, 1].indexOf(1), [1, 2, 1].indexOf(9), [1, 2, 1].indexOf(1, 1)];
''',
    [0, -1, 2],
  );
  supported('list lastIndexOf', r'''
int main() => [1, 2, 1].lastIndexOf(1);
''', 2);
  supported('list indexWhere', r'''
int main() => [1, 2, 3].indexWhere((x) => x > 1);
''', 1);
  supported(
    'list sublist',
    r'''
List main() => [[1, 2, 3, 4].sublist(1), [1, 2, 3, 4].sublist(1, 3), [1, 2, 3].sublist(0, 0), [1, 2, 3].sublist(3)];
''',
    [
      [2, 3, 4],
      [2, 3],
      [],
      [],
    ],
  );
  supportedThrows('list sublist out of range throws', r'''
List main() => [1, 2].sublist(3);
''');
  supported(
    'list getRange',
    r'''
List main() => [1, 2, 3, 4].getRange(1, 3).toList();
''',
    [2, 3],
  );
  supported(
    'list join',
    r'''
List main() => [[1, 2, 3].join(','), [1].join(','), <int>[].join(','), [1, 2].join()];
''',
    ['1,2,3', '1', '', '12'],
  );
  supported(
    'list sort default',
    r'''
List main() { var l = [3, 1, 2]; l.sort(); return l; }
''',
    [1, 2, 3],
  );
  supported(
    'list sort with comparator',
    r'''
List main() { var l = [3, 1, 2]; l.sort((a, b) => b.compareTo(a)); return l; }
''',
    [3, 2, 1],
  );
  supported(
    'list sort strings',
    r'''
List main() { var l = ['b', 'c', 'a']; l.sort(); return l; }
''',
    ['a', 'b', 'c'],
  );
  supported(
    'list sort by key',
    r'''
List main() { var l = ['ccc', 'a', 'bb']; l.sort((a, b) => a.length.compareTo(b.length)); return l; }
''',
    ['a', 'bb', 'ccc'],
  );
  supported(
    'list sort empty and single',
    r'''
List main() { var a = <int>[]; var b = [1]; a.sort(); b.sort(); return [a, b]; }
''',
    [
      [],
      [1],
    ],
  );
  supported(
    'list sort stability not required for equal',
    r'''
List main() { var l = [2, 1, 2, 1]; l.sort(); return l; }
''',
    [1, 1, 2, 2],
  );
  supported(
    'list reversed',
    r'''
List main() => [1, 2, 3].reversed.toList();
''',
    [3, 2, 1],
  );
  supported('list reversed empty', r'''
List main() => <int>[].reversed.toList();
''', []);
  supported(
    'list toList copy independent',
    r'''
List main() { var a = [1]; var b = a.toList(); b.add(2); return [a, b]; }
''',
    [
      [1],
      [1, 2],
    ],
  );
  supported(
    'list toSet',
    r'''
Set main() => [1, 2, 2, 3, 1].toSet();
''',
    {1, 2, 3},
  );
  supported(
    'list take skip',
    r'''
List main() => [[1, 2, 3, 4].take(2).toList(), [1, 2, 3, 4].skip(2).toList(), [1, 2].take(5).toList(), [1, 2].skip(5).toList()];
''',
    [
      [1, 2],
      [3, 4],
      [1, 2],
      [],
    ],
  );
  supported(
    'list takeWhile skipWhile',
    r'''
List main() => [[1, 2, 3, 1].takeWhile((x) => x < 3).toList(), [1, 2, 3, 1].skipWhile((x) => x < 3).toList()];
''',
    [
      [1, 2],
      [3, 1],
    ],
  );
  supported(
    'list expand',
    r'''
List main() => [1, 2].expand((x) => [x, x * 10]).toList();
''',
    [1, 10, 2, 20],
  );
  supported('list forEach', r'''
int main() { var s = 0; [1, 2, 3].forEach((x) { s += x; }); return s; }
''', 6);
  supported(
    'list setAll and fillRange',
    r'''
List main() { var l = [0, 0, 0]; l.setAll(1, [5, 6]); return l; }
''',
    [0, 5, 6],
  );
  supported(
    'list replaceRange',
    r'''
List main() { var l = [1, 2, 3, 4]; l.replaceRange(1, 3, [9]); return l; }
''',
    [1, 9, 4],
  );
  supported(
    'list removeRange',
    r'''
List main() { var l = [1, 2, 3, 4]; l.removeRange(1, 3); return l; }
''',
    [1, 4],
  );
  supported(
    'list shuffle keeps elements',
    r'''
List main() { var l = [1, 2, 3]; l.shuffle(); l.sort(); return l; }
''',
    [1, 2, 3],
  );
  supported(
    'list generate',
    r'''
List main() => List.generate(4, (i) => i * 2);
''',
    [0, 2, 4, 6],
  );
  supported(
    'list filled',
    r'''
List main() => List.filled(3, 0);
''',
    [0, 0, 0],
  );
  supported('list filled zero length', r'''
List main() => List.filled(0, 0);
''', []);
  supported(
    'list from',
    r'''
List main() => List.from([1, 2, 3]);
''',
    [1, 2, 3],
  );
  supported(
    'list of',
    r'''
List main() => List.of([1, 2]);
''',
    [1, 2],
  );
  supported(
    'list unmodifiable',
    r'''
List main() { var l = List.unmodifiable([1, 2]); return l; }
''',
    [1, 2],
  );
  supportedThrows('list unmodifiable add throws', r'''
List main() { var l = List.unmodifiable([1, 2]); l.add(3); return l; }
''');
  wrongResult(
    'list const unmodifiable add throws',
    r'''
List main() { var l = const [1, 2]; l.add(3); return l; }
''',
    dartResult:
        'THROWS: Unsupported operation: Cannot add to an unmodifiable list',
    actual: [1, 2, 3],
  );
  supported('list equality via elements', r'''
bool main() => [1, 2].toString() == [1, 2].toString();
''', true);
  supported('list toString', r'''
String main() => [1, 'a', null].toString();
''', '[1, a, null]');
  supported(
    'list of lists mutate inner',
    r'''
List main() { var l = [[1], [2]]; l[0].add(9); return l; }
''',
    [
      [1, 9],
      [2],
    ],
  );
  wrongResult(
    'list cast and whereType',
    r'''
List main() { List<Object> l = [1, 'a', 2]; return l.whereType<int>().toList(); }
''',
    dartResult: [1, 2],
    actual: [1, 'a', 2],
  );
  supported('list iterator', r'''
int main() { var it = [1, 2].iterator; var s = 0; while (it.moveNext()) { s += it.current; } return s; }
''', 3);
  supported('list elementAt', r'''
int main() => [5, 6, 7].elementAt(2);
''', 7);
  supported(
    'list asMap',
    r'''
Map main() => ['a', 'b'].asMap();
''',
    {0: 'a', 1: 'b'},
  );
  supported(
    'list followedBy',
    r'''
List main() => [1].followedBy([2, 3]).toList();
''',
    [1, 2, 3],
  );
  supported('list max via reduce', r'''
int main() => [3, 9, 2].reduce((a, b) => a > b ? a : b);
''', 9);
  supported('list contains strings', r'''
bool main() => ['a', 'b'].contains('b');
''', true);
  supported('list length large', r'''
int main() { var l = List.filled(1000, 1); return l.length; }
''', 1000);
  supported('list addAll large sum', r'''
int main() { var l = <int>[]; for (var i = 0; i < 1000; i++) { l.add(i); } return l.fold(0, (a, b) => a + b); }
''', 499500);
  supported(
    'map index read',
    r'''
List main() { var m = {'a': 1}; return [m['a'], m['z']]; }
''',
    [1, null],
  );
  supported(
    'map index write',
    r'''
Map main() { var m = {'a': 1}; m['a'] = 2; m['b'] = 3; return m; }
''',
    {'a': 2, 'b': 3},
  );
  supported(
    'map length isEmpty',
    r'''
List main() => [{'a': 1}.length, <String, int>{}.isEmpty, {'a': 1}.isNotEmpty];
''',
    [1, true, true],
  );
  supported(
    'map keys',
    r'''
List main() => {'a': 1, 'b': 2}.keys.toList();
''',
    ['a', 'b'],
  );
  supported(
    'map values',
    r'''
List main() => {'a': 1, 'b': 2}.values.toList();
''',
    [1, 2],
  );
  supported(
    'map entries',
    r'''
List main() => {'a': 1, 'b': 2}.entries.map((e) => '${e.key}:${e.value}').toList();
''',
    ['a:1', 'b:2'],
  );
  supported(
    'map containsKey',
    r'''
List main() { var m = {'a': 1}; return [m.containsKey('a'), m.containsKey('b')]; }
''',
    [true, false],
  );
  supported(
    'map containsValue',
    r'''
List main() { var m = {'a': 1}; return [m.containsValue(1), m.containsValue(2)]; }
''',
    [true, false],
  );
  supported(
    'map putIfAbsent new key',
    r'''
List main() { var m = {'a': 1}; var r = m.putIfAbsent('b', () => 2); return [r, m]; }
''',
    [
      2,
      {'a': 1, 'b': 2},
    ],
  );
  supported(
    'map putIfAbsent existing key',
    r'''
List main() { var m = {'a': 1}; var r = m.putIfAbsent('a', () => 9); return [r, m]; }
''',
    [
      1,
      {'a': 1},
    ],
  );
  supported(
    'map remove existing',
    r'''
List main() { var m = {'a': 1, 'b': 2}; var r = m.remove('a'); return [r, m]; }
''',
    [
      1,
      {'b': 2},
    ],
  );
  supported(
    'map remove missing',
    r'''
List main() { var m = {'a': 1}; var r = m.remove('z'); return [r, m]; }
''',
    [
      null,
      {'a': 1},
    ],
  );
  supported('map forEach', r'''
int main() { var s = 0; var m = {'a': 1, 'b': 2}; m.forEach((k, v) { s += v; }); return s; }
''', 3);
  supported(
    'map addAll',
    r'''
Map main() { var m = {'a': 1}; m.addAll({'b': 2}); return m; }
''',
    {'a': 1, 'b': 2},
  );
  supported('map clear', r'''
Map main() { var m = {'a': 1}; m.clear(); return m; }
''', {});
  supported(
    'map update',
    r'''
Map main() { var m = {'a': 1}; m.update('a', (v) => v + 10); return m; }
''',
    {'a': 11},
  );
  supported(
    'map update missing with ifAbsent',
    r'''
Map main() { var m = {'a': 1}; m.update('b', (v) => v + 10, ifAbsent: () => 5); return m; }
''',
    {'a': 1, 'b': 5},
  );
  supported(
    'map removeWhere',
    r'''
Map main() { var m = {'a': 1, 'b': 2}; m.removeWhere((k, v) => v > 1); return m; }
''',
    {'a': 1},
  );
  supported(
    'map map',
    r'''
Map main() => {'a': 1}.map((k, v) => MapEntry(k + k, v * 2));
''',
    {'aa': 2},
  );
  supported(
    'map fromIterable',
    r'''
Map main() => Map.fromIterable([1, 2], key: (e) => 'k$e', value: (e) => e * 2);
''',
    {'k1': 2, 'k2': 4},
  );
  supported(
    'map from entries',
    r'''
Map main() => Map.fromEntries([MapEntry('a', 1)]);
''',
    {'a': 1},
  );
  supported(
    'map of lists accumulate',
    r'''
Map main() { var m = <String, List<int>>{}; m.putIfAbsent('a', () => []).add(1); m.putIfAbsent('a', () => []).add(2); return m; }
''',
    {
      'a': [1, 2],
    },
  );
  supported(
    'map keys order is insertion',
    r'''
List main() { var m = {}; m['z'] = 1; m['a'] = 2; m['m'] = 3; return m.keys.toList(); }
''',
    ['z', 'a', 'm'],
  );
  supported(
    'map with null value',
    r'''
List main() { var m = <String, int?>{'a': null}; return [m['a'], m.containsKey('a')]; }
''',
    [null, true],
  );
  supported('map toString', r'''
String main() => {'a': 1}.toString();
''', '{a: 1}');
  supported('map length after overwrite', r'''
int main() { var m = {'a': 1}; m['a'] = 2; return m.length; }
''', 1);
  gap(
    'map nested update',
    r'''
Map main() { var m = {'a': {'b': 1}}; m['a']!['b'] = 5; return m; }
''',
    reason:
        'CompileError: TypeError: Cannot use variable of type String as list index at unknown (file package:example/main.dart)',
  );
  supported('map lookup with null-aware default', r'''
int main() { var m = {'a': 1}; return m['z'] ?? -1; }
''', -1);
  supported('map int key lookup', r'''
String main() { var m = {1: 'one'}; return m[1]!; }
''', 'one');
  supported(
    'map keys where',
    r'''
List main() => {'a': 1, 'b': 2, 'c': 3}.keys.where((k) => k != 'b').toList();
''',
    ['a', 'c'],
  );
  supported(
    'map entries sorted',
    r'''
List main() { var m = {'b': 2, 'a': 1}; var k = m.keys.toList()..sort(); return k; }
''',
    ['a', 'b'],
  );
  supported(
    'set add',
    r'''
Set main() { var s = {1}; s.add(2); return s; }
''',
    {1, 2},
  );
  supported(
    'set add returns bool',
    r'''
List main() { var s = {1}; return [s.add(1), s.add(2)]; }
''',
    [false, true],
  );
  supported(
    'set remove',
    r'''
List main() { var s = {1, 2}; return [s.remove(1), s.remove(9), s]; }
''',
    [
      true,
      false,
      {2},
    ],
  );
  supported(
    'set contains',
    r'''
List main() => [{1, 2}.contains(1), {1, 2}.contains(3)];
''',
    [true, false],
  );
  supported(
    'set length isEmpty',
    r'''
List main() => [{1, 2}.length, <int>{}.isEmpty];
''',
    [2, true],
  );
  supported(
    'set union intersection difference',
    r'''
List main() { var a = {1, 2, 3}; var b = {2, 3, 4}; return [a.union(b), a.intersection(b), a.difference(b)]; }
''',
    [
      {1, 2, 3, 4},
      {2, 3},
      {1},
    ],
  );
  supported(
    'set toList',
    r'''
List main() => {3, 1, 2}.toList();
''',
    [3, 1, 2],
  );
  supported(
    'set addAll',
    r'''
Set main() { var s = {1}; s.addAll([2, 3, 1]); return s; }
''',
    {1, 2, 3},
  );
  supported(
    'set map where',
    r'''
List main() => {1, 2, 3}.where((x) => x > 1).map((x) => x * 2).toList();
''',
    [4, 6],
  );
  supported(
    'set containsAll',
    r'''
List main() => [{1, 2, 3}.containsAll([1, 2]), {1}.containsAll([1, 2])];
''',
    [true, false],
  );
  supported('set of strings dedupe', r'''
int main() => {'a', 'b', 'a'}.length;
''', 2);
  supported(
    'set removeWhere',
    r'''
Set main() { var s = {1, 2, 3, 4}; s.removeWhere((x) => x.isEven); return s; }
''',
    {1, 3},
  );
  supported('iterable toList of map entries', r'''
int main() => {'a': 1, 'b': 2}.entries.toList().length;
''', 2);
  supported('nested list and map access', r'''
int main() { var d = {'items': [1, 2, {'x': 5}]}; return ((d['items'] as List)[2] as Map)['x'] as int; }
''', 5);
  supported('list of maps', r'''
String main() { var l = [{'n': 'a'}, {'n': 'b'}]; return l.map((m) => m['n']).join(); }
''', 'ab');
  supported('map of sets', r'''
int main() { var m = <String, Set<int>>{'a': {1, 2}}; return m['a']!.length; }
''', 2);
  supported(
    'list in list flatten',
    r'''
List main() => [[1, 2], [3]].expand((x) => x).toList();
''',
    [1, 2, 3],
  );
  supported(
    'list sort numbers descending',
    r'''
List main() { var l = [5, 1, 9, 3]; l.sort((a, b) => b - a); return l; }
''',
    [9, 5, 3, 1],
  );
  supported(
    'list sort doubles',
    r'''
List main() { var l = [2.5, 1.5, 3.5]; l.sort(); return l; }
''',
    [1.5, 2.5, 3.5],
  );
  supported(
    'list sublist then modify',
    r'''
List main() { var a = [1, 2, 3]; var b = a.sublist(1); b[0] = 9; return [a, b]; }
''',
    [
      [1, 2, 3],
      [9, 3],
    ],
  );
  gap(
    'iterable generate via map on range',
    r'''
List main() => List.generate(3, (i) => i + 1).map((x) => x * x).toList();
''',
    reason:
        'type \'\$List<\$Value?>\' is not a subtype of type \'EvalCallable\' in type cast',
  );
  supported(
    'list min max',
    r'''
List main() { var l = [4, 2, 8]; l.sort(); return [l.first, l.last]; }
''',
    [2, 8],
  );
  supported('list any on empty', r'''
bool main() => <int>[].any((x) => true);
''', false);
  supported(
    'list length via variable',
    r'''
List main() { var a = []; var b = [1]; var c = [1, 2, 3]; return [a.length, b.length, c.length]; }
''',
    [0, 1, 3],
  );
  supported(
    'list isEmpty via variable',
    r'''
List main() { var a = []; var b = [1]; return [a.isEmpty, b.isEmpty, a.isNotEmpty, b.isNotEmpty]; }
''',
    [true, false, false, true],
  );
  supported('list single via variable', r'''
int main() { var l = [4]; return l.single; }
''', 4);
  supported('list reduce via typed variable', r'''
int main() { List<int> l = [1, 2, 3, 4]; return l.reduce((a, b) => a * b); }
''', 24);
  supported('list reduce with explicit param types', r'''
int main() { List<int> l = [1, 2, 3, 4]; return l.reduce((int a, int b) => a + b); }
''', 10);
  supported(
    'list reversed via variable',
    r'''
List main() { var l = [1, 2, 3]; return l.reversed.toList(); }
''',
    [3, 2, 1],
  );
  supported('list reversed empty via variable', r'''
List main() { var l = <int>[]; return l.reversed.toList(); }
''', []);
  supported('list iterator via variable', r'''
int main() { var l = [1, 2]; var it = l.iterator; var s = 0; while (it.moveNext()) { s += it.current; } return s; }
''', 3);
  supported(
    'list toSet via variable',
    r'''
List main() { var l = [1, 2, 2]; var s = l.toSet(); return [s.length, s.contains(2)]; }
''',
    [2, true],
  );
  supported(
    'list expand via variable',
    r'''
List main() { var l = [1, 2]; return l.expand((x) => [x, x * 10]).toList(); }
''',
    [1, 10, 2, 20],
  );
  supported('list indexWhere via variable', r'''
int main() { var l = [1, 2, 3]; return l.indexWhere((x) => x > 1); }
''', 1);
  supported(
    'list sort with comparator typed',
    r'''
List main() { List<int> l = [3, 1, 2]; l.sort((a, b) => b.compareTo(a)); return l; }
''',
    [3, 2, 1],
  );
  supported(
    'list sort with comparator subtraction',
    r'''
List main() { var l = [3, 1, 2]; l.sort((a, b) => a - b); return l; }
''',
    [1, 2, 3],
  );
  supported(
    'list sort with comparator explicit param types',
    r'''
List main() { var l = [1, 3, 2]; l.sort((int a, int b) => b - a); return l; }
''',
    [3, 2, 1],
  );
  supported(
    'list sort with named comparator function',
    r'''
int desc(int a, int b) => b - a;
List main() { var l = [1, 3, 2]; l.sort(desc); return l; }
''',
    [3, 2, 1],
  );
  supported(
    'list sort with comparator already sorted descending input',
    r'''
List main() { var l = [3, 2, 1]; l.sort((a, b) => a - b); return l; }
''',
    [1, 2, 3],
  );
  wrongResult(
    'list whereType via variable',
    r'''
List main() { List<Object> l = [1, 'a', 2]; var r = l.whereType<int>().toList(); return r; }
''',
    dartResult: [1, 2],
    actual: [1, 'a', 2],
  );
  wrongResult(
    'list const add throws via variable',
    r'''
List main() { var l = const [1, 2]; try { l.add(3); } catch (e) { return ['threw']; } return l; }
''',
    dartResult: ['threw'],
    actual: [1, 2, 3],
  );
  supported(
    'map length via variable',
    r'''
List main() { var m = {'a': 1}; var e = <String, int>{}; return [m.length, e.length, e.isEmpty, m.isNotEmpty]; }
''',
    [1, 0, true, true],
  );
  supported(
    'map keys via variable',
    r'''
List main() { var m = {'a': 1, 'b': 2}; return m.keys.toList(); }
''',
    ['a', 'b'],
  );
  supported(
    'map values via variable',
    r'''
List main() { var m = {'a': 1, 'b': 2}; return m.values.toList(); }
''',
    [1, 2],
  );
  supported(
    'map entries via variable',
    r'''
List main() { var m = {'a': 1, 'b': 2}; return m.entries.map((e) => '${e.key}:${e.value}').toList(); }
''',
    ['a:1', 'b:2'],
  );
  supported(
    'map keys where via variable',
    r'''
List main() { var m = {'a': 1, 'b': 2, 'c': 3}; return m.keys.where((k) => k != 'b').toList(); }
''',
    ['a', 'c'],
  );
  supported('map entries length via variable', r'''
int main() { var m = {'a': 1, 'b': 2}; return m.entries.toList().length; }
''', 2);
  supported(
    'map putIfAbsent via typed variable',
    r'''
List main() { Map<String, int> m = {'a': 1}; var r = m.putIfAbsent('b', () => 2); return [r, m]; }
''',
    [
      2,
      {'a': 1, 'b': 2},
    ],
  );
  supported('map clear via typed variable', r'''
Map main() { Map<String, int> m = {'a': 1}; m.clear(); return m; }
''', {});
  supported('map containsValue via typed variable', r'''
bool main() { Map<String, int> m = {'a': 1}; return m.containsValue(1); }
''', true);
  supported(
    'map update via typed variable',
    r'''
Map main() { Map<String, int> m = {'a': 1}; m.update('a', (v) => v + 10); return m; }
''',
    {'a': 11},
  );
  supported(
    'map removeWhere via typed variable',
    r'''
Map main() { Map<String, int> m = {'a': 1, 'b': 2}; m.removeWhere((k, v) => v > 1); return m; }
''',
    {'a': 1},
  );
  supported(
    'map keys sorted via variable',
    r'''
List main() { var m = {'b': 2, 'a': 1}; var k = m.keys.toList(); k.sort(); return k; }
''',
    ['a', 'b'],
  );
  supported(
    'set length via variable',
    r'''
List main() { var s = {1, 2}; var e = <int>{}; return [s.length, e.length, e.isEmpty]; }
''',
    [2, 0, true],
  );
  supported(
    'set add return via variable',
    r'''
List main() { var s = {1}; var a = s.add(1); var b = s.add(2); return [a, b]; }
''',
    [false, true],
  );
  supported('set add then length', r'''
int main() { var s = {1}; s.add(1); s.add(2); return s.length; }
''', 2);
  supported('set of strings dedupe via variable', r'''
int main() { var s = {'a', 'b', 'a'}; return s.length; }
''', 2);
  supported('set containsAll via variable', r'''
bool main() { var s = {1, 2, 3}; return s.containsAll([1, 2]); }
''', true);
  supported(
    'set removeWhere via variable',
    r'''
Set main() { Set<int> s = {1, 2, 3, 4}; s.removeWhere((x) => x.isEven); return s; }
''',
    {1, 3},
  );
  gap(
    'set spread into list via variable',
    r'''
List main() { var s = {1, 2}; var l = [...s]; return l; }
''',
    reason:
        'dart_eval runtime exception: type \'\$Set<\$Value>\' is not a subtype of type \'List<dynamic>\' in type cast',
  );
  supported(
    'list flatten via variable',
    r'''
List main() { var l = [[1, 2], [3]]; return l.expand((x) => x).toList(); }
''',
    [1, 2, 3],
  );
  gap(
    'list generate then map via variable',
    r'''
List main() { var l = List.generate(3, (i) => i + 1); return l.map((x) => x * x).toList(); }
''',
    reason:
        'type \'\$List<\$Value?>\' is not a subtype of type \'EvalCallable\' in type cast',
  );
  gap(
    'null-aware spread null typed',
    r'''
List main() { List<int>? a; var r = [1, ...?a, 2]; return r; }
''',
    reason:
        'dart_eval runtime exception: type \'\$null\' is not a subtype of type \'Iterable<dynamic>\' in type cast',
  );
  supported(
    'map with list values add',
    r'''
Map main() { var m = <String, List<int>>{'a': []}; m['a']!.add(1); return m; }
''',
    {
      'a': [1],
    },
  );
  supported('map nested access via variable', r'''
int main() { var m = {'a': {'b': 1}}; var inner = m['a']!; return inner['b']!; }
''', 1);
}

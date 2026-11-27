import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  gap(
    'DateTime utc constructor fields',
    r'''
List main() { var d = DateTime.utc(2024, 3, 15, 10, 30, 45); return [d.year, d.month, d.day, d.hour, d.minute, d.second]; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime utc defaults',
    r'''
List main() { var d = DateTime.utc(2024); return [d.month, d.day, d.hour]; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime weekday',
    r'''
int main() => DateTime.utc(2024, 3, 15).weekday;
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime millisecondsSinceEpoch',
    r'''
int main() => DateTime.utc(1970, 1, 2).millisecondsSinceEpoch;
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime fromMillisecondsSinceEpoch utc',
    r'''
List main() { var d = DateTime.fromMillisecondsSinceEpoch(86400000, isUtc: true); return [d.year, d.month, d.day]; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.fromMillisecondsSinceEpoch at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime isUtc',
    r'''
bool main() => DateTime.utc(2024).isUtc;
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime add Duration',
    r'''
List main() { var d = DateTime.utc(2024, 1, 31).add(Duration(days: 1)); return [d.month, d.day]; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime subtract Duration',
    r'''
List main() { var d = DateTime.utc(2024, 3, 1).subtract(Duration(days: 1)); return [d.month, d.day]; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime difference',
    r'''
int main() => DateTime.utc(2024, 1, 2).difference(DateTime.utc(2024, 1, 1)).inHours;
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime difference negative',
    r'''
int main() => DateTime.utc(2024, 1, 1).difference(DateTime.utc(2024, 1, 2)).inDays;
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime compareTo isBefore isAfter',
    r'''
List main() { var a = DateTime.utc(2024, 1, 1); var b = DateTime.utc(2024, 1, 2); return [a.isBefore(b), a.isAfter(b), a.compareTo(b) < 0, a.isAtSameMomentAs(a)]; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime equality',
    r'''
bool main() => DateTime.utc(2024, 1, 1) == DateTime.utc(2024, 1, 1);
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime leap year Feb 29',
    r'''
List main() { var d = DateTime.utc(2024, 2, 29); return [d.month, d.day]; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime overflow month normalizes',
    r'''
List main() { var d = DateTime.utc(2024, 13, 1); return [d.year, d.month]; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  supported(
    'DateTime parse iso',
    r'''
List main() { var d = DateTime.parse('2024-03-15T10:30:00Z'); return [d.year, d.month, d.day, d.hour, d.isUtc]; }
''',
    [2024, 3, 15, 10, true],
  );
  supported(
    'DateTime parse date only',
    r'''
List main() { var d = DateTime.parse('2024-03-15'); return [d.year, d.month, d.day]; }
''',
    [2024, 3, 15],
  );
  supportedThrows('DateTime parse invalid throws', r'''
int main() => DateTime.parse('nope').year;
''');
  supported('DateTime tryParse invalid', r'''
bool main() => DateTime.tryParse('nope') == null;
''', true);
  gap(
    'DateTime toIso8601String utc',
    r'''
String main() => DateTime.utc(2024, 3, 15, 1, 2, 3).toIso8601String();
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  supported('DateTime now is after epoch', r'''
bool main() => DateTime.now().year >= 2024;
''', true);
  gap(
    'DateTime toString utc',
    r'''
String main() => DateTime.utc(2024, 3, 15).toString();
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  gap(
    'DateTime copy via constructor',
    r'''
int main() { var d = DateTime.utc(2024, 3, 15); var e = DateTime.utc(d.year, d.month, d.day + 20); return e.month; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.utc at unknown (file package:example/main.dart)',
  );
  supported(
    'Duration constructor components',
    r'''
List main() { var d = Duration(days: 1, hours: 2, minutes: 3, seconds: 4, milliseconds: 5); return [d.inDays, d.inHours, d.inMinutes, d.inSeconds, d.inMilliseconds]; }
''',
    [1, 26, 1563, 93784, 93784005],
  );
  supported(
    'Duration zero',
    r'''
List main() => [Duration.zero.inSeconds, Duration().inMilliseconds];
''',
    [0, 0],
  );
  gap(
    'Duration addition',
    r'''
int main() => (Duration(seconds: 30) + Duration(seconds: 45)).inSeconds;
''',
    reason:
        'CompileError: Unknown method Duration.+ at unknown (file package:example/main.dart)',
  );
  gap(
    'Duration subtraction negative',
    r'''
int main() => (Duration(seconds: 1) - Duration(seconds: 3)).inSeconds;
''',
    reason:
        'CompileError: Unknown method Duration.- at unknown (file package:example/main.dart)',
  );
  gap('Duration multiplication', r'''
int main() => (Duration(seconds: 5) * 3).inSeconds;
''', reason: 'dart_eval runtime exception: UnimplementedError: \$Object.*');
  supported(
    'Duration comparison',
    r'''
List main() => [Duration(seconds: 1) < Duration(seconds: 2), Duration(seconds: 2) > Duration(seconds: 1), Duration(seconds: 1) == Duration(milliseconds: 1000)];
''',
    [true, true, true],
  );
  supported(
    'Duration isNegative',
    r'''
List main() => [Duration(seconds: -1).isNegative, Duration(seconds: 1).isNegative];
''',
    [true, false],
  );
  gap(
    'Duration abs',
    r'''
int main() => Duration(seconds: -5).abs().inSeconds;
''',
    reason:
        'CompileError: Unknown method Duration.abs at "Duration(seconds: -5..." (file package:example/main.dart)',
  );
  supported(
    'Duration truncating getters',
    r'''
List main() { var d = Duration(milliseconds: 1999); return [d.inSeconds, d.inMilliseconds]; }
''',
    [1, 1999],
  );
  supported('Duration microseconds', r'''
int main() => Duration(milliseconds: 2).inMicroseconds;
''', 2000);
  supported('Duration toString', r'''
String main() => Duration(hours: 1, minutes: 2, seconds: 3).toString();
''', '1:02:03.000000');
  supported(
    'RegExp hasMatch',
    r'''
List main() { var r = RegExp(r'^\d+$'); return [r.hasMatch('123'), r.hasMatch('12a'), r.hasMatch('')]; }
''',
    [true, false, false],
  );
  supported(
    'RegExp firstMatch group',
    r'''
List main() { var m = RegExp(r'(\w+)@(\w+)\.com').firstMatch('me@site.com'); return [m!.group(0), m.group(1), m.group(2)]; }
''',
    ['me@site.com', 'me', 'site'],
  );
  supported('RegExp firstMatch no match', r'''
bool main() => RegExp(r'\d').firstMatch('abc') == null;
''', true);
  supported(
    'RegExp allMatches',
    r'''
List main() => RegExp(r'\d+').allMatches('a1b22c333').map((m) => m.group(0)).toList();
''',
    ['1', '22', '333'],
  );
  supported(
    'RegExp case insensitive',
    r'''
List main() { var r = RegExp('abc', caseSensitive: false); return [r.hasMatch('ABC'), RegExp('abc').hasMatch('ABC')]; }
''',
    [true, false],
  );
  supported(
    'RegExp multiLine',
    r'''
List main() { var r = RegExp(r'^b', multiLine: true); return [r.hasMatch('a\nb'), RegExp(r'^b').hasMatch('a\nb')]; }
''',
    [true, false],
  );
  supported('RegExp unicode Khmer', r'''
bool main() => RegExp(r'[ក-៿]+').hasMatch('សួស្តី');
''', true);
  gap(
    'RegExp replaceAllMapped',
    r'''
String main() => 'a1b2'.replaceAllMapped(RegExp(r'\d'), (m) => '<${m.group(0)}>');
''',
    reason:
        'CompileError: Unknown method String.replaceAllMapped at "\'a1b2\'.replaceAllMap..." (file package:example/main.dart)',
  );
  supported(
    'RegExp match start end',
    r'''
List main() { var m = RegExp(r'b+').firstMatch('aabbbc')!; return [m.start, m.end]; }
''',
    [2, 5],
  );
  supported(
    'RegExp stringMatch',
    r'''
List main() => [RegExp(r'\d+').stringMatch('ab123'), RegExp(r'\d+').stringMatch('ab')];
''',
    ['123', null],
  );
  supportedThrows('RegExp invalid pattern throws', r'''
bool main() => RegExp(r'(').hasMatch('a');
''');
  supported('RegExp ReDoS safe small input', r'''
bool main() => RegExp(r'^(a+)+$').hasMatch('aaaaaaaaaaaaaaaa');
''', true);
  gap(
    'RegExp pattern property',
    r'''
String main() => RegExp(r'\d+').pattern;
''',
    reason: 'dart_eval runtime exception: UnimplementedError: \$Object.pattern',
  );
  supported(
    'Uri parse components',
    r'''
List main() { var u = Uri.parse('https://example.com:8080/a/b?x=1&y=2#frag'); return [u.scheme, u.host, u.port, u.path, u.query, u.fragment]; }
''',
    ['https', 'example.com', 8080, '/a/b', 'x=1&y=2', 'frag'],
  );
  supported(
    'Uri parse queryParameters',
    r'''
Map main() => Uri.parse('https://e.com/?a=1&b=two').queryParameters;
''',
    {'a': '1', 'b': 'two'},
  );
  supported('Uri default port', r'''
int main() => Uri.parse('https://e.com/').port;
''', 443);
  supported(
    'Uri pathSegments',
    r'''
List main() => Uri.parse('https://e.com/a/b/c').pathSegments;
''',
    ['a', 'b', 'c'],
  );
  supported('Uri encodeComponent', r'''
String main() => Uri.encodeComponent('a b&c/d');
''', 'a%20b%26c%2Fd');
  supported('Uri decodeComponent', r'''
String main() => Uri.decodeComponent('a%20b%26c');
''', 'a b&c');
  supported('Uri encodeFull', r'''
String main() => Uri.encodeFull('http://e.com/a b');
''', 'http://e.com/a%20b');
  supported('Uri toString round trip', r'''
String main() => Uri.parse('https://e.com/a?b=1').toString();
''', 'https://e.com/a?b=1');
  gap(
    'Uri constructor https',
    r'''
String main() => Uri(scheme: 'https', host: 'e.com', path: '/x', queryParameters: {'a': '1'}).toString();
''',
    reason:
        'CompileError: Class "Uri" does not have a default constructor at "Uri(scheme: \'https\',..." (file package:example/main.dart)',
  );
  supported(
    'Uri hasScheme and isAbsolute',
    r'''
List main() => [Uri.parse('https://e.com').isAbsolute, Uri.parse('/rel').isAbsolute, Uri.parse('/rel').hasScheme];
''',
    [true, false, false],
  );
  supported('Uri resolve', r'''
String main() => Uri.parse('https://e.com/a/b').resolve('../c').toString();
''', 'https://e.com/c');
  supported('Uri unicode path', r'''
String main() => Uri.parse('https://e.com/កម្ពុជា').pathSegments.first;
''', 'កម្ពុជា');
  supportedThrows('Uri parse invalid port throws', r'''
int main() => Uri.parse('http://e.com:abc/').port;
''');
  supported('Uri tryParse', r'''
bool main() => Uri.tryParse('http://[') == null;
''', true);
  supported('Uri.https', r'''
String main() => Uri.https('e.com', '/p', {'q': 'v'}).toString();
''', 'https://e.com/p?q=v');
  supported('Uri origin userInfo', r'''
String main() => Uri.parse('https://user:pw@e.com/').userInfo;
''', 'user:pw');
  supported(
    'math max min ints',
    r'''
import 'dart:math';
List main() => [max(1, 2), min(1, 2), max(-1, -2), min(5, 5)];
''',
    [2, 1, -1, 5],
  );
  supported(
    'math max min doubles',
    r'''
import 'dart:math';
List main() => [max(1.5, 2.5), min(1.5, 2.5)];
''',
    [2.5, 1.5],
  );
  supported('math max mixed int double', r'''
import 'dart:math';
num main() => max(1, 2.5);
''', 2.5);
  supported(
    'math sqrt',
    r'''
import 'dart:math';
List main() => [sqrt(16), sqrt(2), sqrt(0)];
''',
    [4.0, 1.4142135623730951, 0.0],
  );
  supported('math sqrt negative is nan', r'''
import 'dart:math';
bool main() => sqrt(-1).isNaN;
''', true);
  supported(
    'math pow',
    r'''
import 'dart:math';
List main() => [pow(2, 10), pow(2, 0), pow(2, -1), pow(2.5, 2)];
''',
    [1024, 1, 0.5, 6.25],
  );
  supported('math pow large int', r'''
import 'dart:math';
num main() => pow(2, 40);
''', 1099511627776);
  supported(
    'math trig',
    r'''
import 'dart:math';
List main() => [sin(0), cos(0), tan(0)];
''',
    [0.0, 1.0, 0.0],
  );
  supported(
    'math atan2 and pi',
    r'''
import 'dart:math';
List main() => [pi > 3.14 && pi < 3.15, atan2(0, 1)];
''',
    [true, 0.0],
  );
  supported(
    'math log exp',
    r'''
import 'dart:math';
List main() => [log(1), exp(0), log(e)];
''',
    [0.0, 1.0, 1.0],
  );
  supported(
    'math ceil floor round on doubles',
    r'''
List main() => [1.2.ceil(), 1.8.floor(), 1.5.round(), (-1.5).round(), 2.5.round()];
''',
    [2, 1, 2, -2, 3],
  );
  supported(
    'math abs',
    r'''
List main() => [(-3).abs(), (-3.5).abs(), 0.abs()];
''',
    [3, 3.5, 0],
  );
  supported('Random with seed is deterministic', r'''
import 'dart:math';
bool main() { var a = Random(42); var b = Random(42); return a.nextInt(1000) == b.nextInt(1000) && a.nextInt(1000) == b.nextInt(1000); }
''', true);
  supported('Random nextInt range', r'''
import 'dart:math';
bool main() { var r = Random(1); for (var i = 0; i < 100; i++) { var v = r.nextInt(10); if (v < 0 || v >= 10) return false; } return true; }
''', true);
  supported('Random nextInt one', r'''
import 'dart:math';
int main() => Random(3).nextInt(1);
''', 0);
  supported('Random nextDouble range', r'''
import 'dart:math';
bool main() { var r = Random(1); for (var i = 0; i < 50; i++) { var v = r.nextDouble(); if (v < 0 || v >= 1) return false; } return true; }
''', true);
  supported('Random nextBool returns bool', r'''
import 'dart:math';
bool main() => Random(5).nextBool() is bool;
''', true);
  supported(
    'Random seeded values match Dart',
    r'''
import 'dart:math';
List main() { var r = Random(42); return [r.nextInt(100), r.nextInt(100), r.nextInt(100)]; }
''',
    [87, 58, 4],
  );
  supportedThrows('Random nextInt zero throws', r'''
import 'dart:math';
int main() => Random(1).nextInt(0);
''');
  supported('json encode map', r'''
import 'dart:convert';
String main() => jsonEncode({'a': 1, 'b': [true, null, 'x'], 'c': {'d': 1.5}});
''', '{"a":1,"b":[true,null,"x"],"c":{"d":1.5}}');
  supported('json encode list', r'''
import 'dart:convert';
String main() => jsonEncode([1, 'a', null]);
''', '[1,"a",null]');
  supported('json encode string escapes', r'''
import 'dart:convert';
String main() => jsonEncode('a"b\n');
''', '"a\\"b\\n"');
  supported('json encode unicode', r'''
import 'dart:convert';
String main() => jsonEncode('សួស្តី 😀');
''', '"សួស្តី 😀"');
  supported(
    'json encode empty',
    r'''
import 'dart:convert';
List main() => [jsonEncode({}), jsonEncode([]), jsonEncode(''), jsonEncode(null), jsonEncode(0)];
''',
    ['{}', '[]', '""', 'null', '0'],
  );
  supported(
    'json decode map',
    r'''
import 'dart:convert';
Map main() => jsonDecode('{"a":1,"b":[1,2],"c":{"d":null}}');
''',
    {
      'a': 1,
      'b': [1, 2],
      'c': {'d': null},
    },
  );
  supported(
    'json decode list',
    r'''
import 'dart:convert';
List main() => jsonDecode('[1,2.5,"x",true,null]');
''',
    [1, 2.5, 'x', true, null],
  );
  supported(
    'json decode scalars',
    r'''
import 'dart:convert';
List main() => [jsonDecode('1'), jsonDecode('"s"'), jsonDecode('true'), jsonDecode('null'), jsonDecode('1.5')];
''',
    [1, 's', true, null, 1.5],
  );
  supportedThrows('json decode invalid throws', r'''
import 'dart:convert';
Object? main() => jsonDecode('{bad');
''');
  supportedThrows('json decode empty throws', r'''
import 'dart:convert';
Object? main() => jsonDecode('');
''');
  supported(
    'json round trip',
    r'''
import 'dart:convert';
Object? main() { var src = {'a': [1, 2, {'b': 'c'}], 'n': null, 'f': 1.5, 't': true}; return jsonDecode(jsonEncode(src)); }
''',
    {
      'a': [
        1,
        2,
        {'b': 'c'},
      ],
      'n': null,
      'f': 1.5,
      't': true,
    },
  );
  supported(
    'json round trip unicode',
    r'''
import 'dart:convert';
Object? main() => jsonDecode(jsonEncode({'k': 'សួស្តី مرحبا 😀'}));
''',
    {'k': 'សួស្តី مرحبا 😀'},
  );
  supported('json decode nested access', r'''
import 'dart:convert';
int main() { var m = jsonDecode('{"a":{"b":[10,20]}}'); return m['a']['b'][1]; }
''', 20);
  supported('json decode large int', r'''
import 'dart:convert';
int main() => jsonDecode('123456789012');
''', 123456789012);
  supported('json encode nested depth', r'''
import 'dart:convert';
String main() { Object? v = 1; for (var i = 0; i < 20; i++) { v = [v]; } return jsonEncode(v); }
''', '[[[[[[[[[[[[[[[[[[[[1]]]]]]]]]]]]]]]]]]]]');
  gap('json encode toEncodable via class', r'''
import 'dart:convert';
class P { int x = 1; Map toJson() => {'x': x}; P(); }
String main() => jsonEncode(P());
''', reason: 'dart_eval runtime exception: UnimplementedError');
  supportedThrows('json encode map int keys throws', r'''
import 'dart:convert';
String main() => jsonEncode({1: 'a'});
''');
  supported(
    'utf8 encode ascii',
    r'''
import 'dart:convert';
List main() => utf8.encode('abc');
''',
    [97, 98, 99],
  );
  supported(
    'utf8 encode multibyte',
    r'''
import 'dart:convert';
List main() => utf8.encode('é');
''',
    [195, 169],
  );
  supported('utf8 encode Khmer length', r'''
import 'dart:convert';
int main() => utf8.encode('ក').length;
''', 3);
  supported(
    'utf8 encode emoji',
    r'''
import 'dart:convert';
List main() => utf8.encode('😀');
''',
    [240, 159, 152, 128],
  );
  supported('utf8 decode', r'''
import 'dart:convert';
String main() => utf8.decode([104, 105]);
''', 'hi');
  supported('utf8 round trip', r'''
import 'dart:convert';
String main() => utf8.decode(utf8.encode('សួស្តី مرحبا 😀'));
''', 'សួស្តី مرحبا 😀');
  supportedThrows('utf8 decode invalid throws', r'''
import 'dart:convert';
String main() => utf8.decode([0xff, 0xfe]);
''');
  supported('utf8 decode invalid allowMalformed', r'''
import 'dart:convert';
String main() => utf8.decode([0xff], allowMalformed: true);
''', '�');
  gap(
    'base64 encode decode',
    r'''
import 'dart:convert';
List main() => [base64Encode([104, 105]), base64Decode('aGk=')];
''',
    reason:
        'CompileError: Could not find declaration "base64Encode" at "base64Encode" (file package:example/main.dart)',
  );
  supported('print returns without error', r'''
int main() { print('hello'); return 1; }
''', 1);
  supported('print of various values', r'''
int main() { print(1); print('a'); print(null); print([1, 2]); print({'a': 1}); return 2; }
''', 2);
  supported('print unicode', r'''
int main() { print('សួស្តី مرحبا 😀'); return 3; }
''', 3);
  supported('print empty string', r'''
int main() { print(''); return 4; }
''', 4);
  supported(
    'identical on ints and strings',
    r'''
List main() => [identical(1, 1), identical('a', 'a')];
''',
    [true, true],
  );
  supported('Object hashCode equal for equal ints', r'''
bool main() => 5.hashCode == 5.hashCode;
''', true);
  gap(
    'Comparable compare ints',
    r'''
int main() => Comparable.compare(1, 2);
''',
    reason:
        'CompileError: Cannot find static method Comparable.compare at unknown (file package:example/main.dart)',
  );
  supported(
    'num clamp and toInt',
    r'''
List main() => [5.7.clamp(0, 5), (-5).clamp(0, 5), 7.9.toInt()];
''',
    [5, 0, 7],
  );
  gap(
    'Stopwatch measures non-negative',
    r'''
bool main() { var s = Stopwatch()..start(); s.stop(); return s.elapsedMilliseconds >= 0; }
''',
    reason:
        'CompileError: Could not find declaration "Stopwatch" at "Stopwatch" (file package:example/main.dart)',
  );
  supported(
    'int bit length and toUnsigned',
    r'''
List main() => [255.bitLength, 0.bitLength, 256.bitLength];
''',
    [8, 0, 9],
  );
  gap(
    'BigInt basic',
    r'''
List main() => [BigInt.from(5) * BigInt.from(4), BigInt.parse('123456789012345678901234567890').toString()];
''',
    reason:
        'CompileError: Could not find declaration "BigInt" at "BigInt" (file package:example/main.dart)',
  );
  supported('Iterable generate via List.generate and sum', r'''
int main() => List.generate(5, (i) => i).fold(0, (a, b) => a + b);
''', 10);
  supported('Symbol creation', r'''
bool main() => #abc == #abc;
''', true);
  supported('Type literal comparison', r'''
bool main() => int == int;
''', true);
  supported('Null type check', r'''
bool main() { Object? n; return n is Null; }
''', true);
  supported(
    'DateTime local constructor fields',
    r'''
List main() { var d = DateTime(2024, 3, 15, 10, 30, 45); return [d.year, d.month, d.day, d.hour, d.minute, d.second]; }
''',
    [2024, 3, 15, 10, 30, 45],
  );
  supported('DateTime local weekday', r'''
int main() => DateTime(2024, 3, 15).weekday;
''', 5);
  supported(
    'DateTime local add Duration days',
    r'''
List main() { var d = DateTime(2024, 1, 31).add(Duration(days: 1)); return [d.month, d.day]; }
''',
    [2, 1],
  );
  supported('DateTime local difference days', r'''
int main() => DateTime(2024, 3, 1).difference(DateTime(2024, 2, 1)).inDays;
''', 29);
  supported(
    'DateTime local compare',
    r'''
List main() { var a = DateTime(2024, 1, 1); var b = DateTime(2024, 1, 2); return [a.isBefore(b), a.isAfter(b), a == DateTime(2024, 1, 1)]; }
''',
    [true, false, true],
  );
  supported(
    'DateTime local leap day',
    r'''
List main() { var d = DateTime(2024, 2, 29); return [d.month, d.day]; }
''',
    [2, 29],
  );
  supported(
    'DateTime local month overflow',
    r'''
List main() { var d = DateTime(2024, 13, 1); return [d.year, d.month]; }
''',
    [2025, 1],
  );
  gap(
    'DateTime local millisecondsSinceEpoch roundtrip',
    r'''
int main() { var d = DateTime(2024, 5, 5); return DateTime.fromMillisecondsSinceEpoch(d.millisecondsSinceEpoch).day; }
''',
    reason:
        'CompileError: Cannot find static method DateTime.fromMillisecondsSinceEpoch at unknown (file package:example/main.dart)',
  );
  supported(
    'math max ints via variables',
    r'''
import 'dart:math';
List main() { int a = 1; int b = 2; return [max(a, b), min(a, b)]; }
''',
    [2, 1],
  );
  supported('math max untyped via num variables', r'''
import 'dart:math';
num main() { num a = 1; num b = 2; return max(a, b); }
''', 2);
  supported('math max min via var assignment', r'''
import 'dart:math';
int main() { var m = max(3, 9); return m; }
''', 9);
  supported('math min assigned to var', r'''
import 'dart:math';
num main() { var m = min(3.5, 9.5); return m; }
''', 3.5);
  supported('Duration plus via methods', r'''
int main() { var a = Duration(seconds: 30); var b = Duration(seconds: 45); return a.inSeconds + b.inSeconds; }
''', 75);
}

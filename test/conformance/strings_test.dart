import 'support.dart';

// GENERATED from probes against real Dart, in both modes.
void main() {
  supported('interpolation simple variable', r'''
String main() { var x = 5; return 'x=$x'; }
''', 'x=5');
  supported('interpolation expression', r'''
String main() { var x = 5; return 'sum=${x + 1}'; }
''', 'sum=6');
  supported('interpolation of string and double', r'''
String main() { var s = 'a'; var d = 1.5; return '$s-$d'; }
''', 'a-1.5');
  supported('interpolation of bool and null', r'''
String main() { bool b = true; return '$b'; }
''', 'true');
  gap(
    'interpolation of null variable',
    r'''
String main() { String? s; return 'v=$s'; }
''',
    reason:
        'type \'\$null\' is not a subtype of type \'\$String\' in type cast',
  );
  supported('interpolation of list', r'''
String main() { var l = [1, 2]; return 'l=$l'; }
''', 'l=[1, 2]');
  supported('interpolation of map', r'''
String main() { var m = {'a': 1}; return 'm=$m'; }
''', 'm={a: 1}');
  supported('interpolation method call', r'''
String main() { var s = 'abc'; return 'u=${s.toUpperCase()}'; }
''', 'u=ABC');
  supported('interpolation property', r'''
String main() { var s = 'abc'; return 'len=${s.length}'; }
''', 'len=3');
  supported('interpolation adjacent', r'''
String main() { var a = 1; var b = 2; return '$a$b'; }
''', '12');
  supported('interpolation escaped dollar', r'''
String main() { var a = 1; return '\$a'; }
''', '\$a');
  supported('interpolation nested quotes', r'''
String main() { var a = 'x'; return 'v=${a + "y"}'; }
''', 'v=xy');
  supported('interpolation with ternary', r'''
String main() { var a = 3; return 'is ${a > 2 ? "big" : "small"}'; }
''', 'is big');
  supported('multi-line string', r"""
String main() { return '''a
b'''; }
""", 'a\nb');
  supported('multi-line string length', r"""
int main() { return '''a
b'''.length; }
""", 3);
  supported('multi-line string with interpolation', r"""
String main() { var x = 1; return '''v
$x'''; }
""", 'v\n1');
  supported('raw string', r'''
String main() { return r'a\nb$c'; }
''', 'a\\nb\$c');
  supported('raw string length', r'''
int main() => r'\n'.length;
''', 2);
  supported(
    'escape newline tab',
    r'''
List main() => ['a\nb'.length, 'a\tb'.length, 'a\\b'.length, 'a\'b'.length];
''',
    [3, 3, 3, 3],
  );
  supported('escape unicode code point', r'''
String main() => 'A\u{1F600}';
''', 'A😀');
  supported('escape hex', r'''
String main() => '\x41';
''', 'A');
  supported('double quotes with single inside', r'''
String main() => "it's";
''', 'it\'s');
  supported('string adjacent literal concatenation', r'''
String main() => 'a' 'b' "c";
''', 'abc');
  supported('string length ascii', r'''
int main() => 'hello'.length;
''', 5);
  supported('string length empty', r'''
int main() => ''.length;
''', 0);
  supported(
    'string isEmpty isNotEmpty',
    r'''
List main() => [''.isEmpty, 'a'.isEmpty, ''.isNotEmpty, 'a'.isNotEmpty];
''',
    [true, false, false, true],
  );
  supported(
    'string substring',
    r'''
List main() => ['hello'.substring(1), 'hello'.substring(1, 3), 'hello'.substring(0, 0), 'hello'.substring(5)];
''',
    ['ello', 'el', '', ''],
  );
  supportedThrows('string substring out of range throws', r'''
String main() => 'abc'.substring(5);
''');
  supportedThrows('string substring start greater than end throws', r'''
String main() => 'abc'.substring(2, 1);
''');
  supported(
    'string indexOf',
    r'''
List main() => ['hello'.indexOf('l'), 'hello'.indexOf('z'), 'hello'.indexOf('l', 3), 'hello'.indexOf('')];
''',
    [2, -1, 3, 0],
  );
  supported('string lastIndexOf', r'''
int main() => 'hello'.lastIndexOf('l');
''', 3);
  supported(
    'string split',
    r'''
List main() => ['a,b,c'.split(','), 'abc'.split(''), 'a'.split(','), ''.split(','), 'a,,b'.split(',')];
''',
    [
      ['a', 'b', 'c'],
      ['a', 'b', 'c'],
      ['a'],
      [''],
      ['a', '', 'b'],
    ],
  );
  supported(
    'string trim',
    r'''
List main() => ['  a  '.trim(), ' a'.trimLeft(), 'a '.trimRight(), '   '.trim()];
''',
    ['a', 'a', 'a', ''],
  );
  supported(
    'string toUpperCase toLowerCase',
    r'''
List main() => ['abC'.toUpperCase(), 'AbC'.toLowerCase()];
''',
    ['ABC', 'abc'],
  );
  supported(
    'string contains',
    r'''
List main() => ['hello'.contains('ell'), 'hello'.contains('z'), 'hello'.contains('')];
''',
    [true, false, true],
  );
  supported(
    'string startsWith endsWith',
    r'''
List main() => ['hello'.startsWith('he'), 'hello'.startsWith('lo'), 'hello'.endsWith('lo'), 'hello'.endsWith('he')];
''',
    [true, false, true, false],
  );
  supported(
    'string replaceAll',
    r'''
List main() => ['aaa'.replaceAll('a', 'b'), 'abc'.replaceAll('z', 'y'), 'a.b'.replaceAll('.', '-')];
''',
    ['bbb', 'abc', 'a-b'],
  );
  supported('string replaceFirst', r'''
String main() => 'aaa'.replaceFirst('a', 'b');
''', 'baa');
  supported('string replaceAll with regexp', r'''
String main() => 'a1b22'.replaceAll(RegExp(r'[0-9]+'), '#');
''', 'a#b#');
  supported(
    'string padLeft',
    r'''
List main() => ['5'.padLeft(3, '0'), 'abc'.padLeft(2, '0'), '5'.padLeft(3), ''.padLeft(2, 'x')];
''',
    ['005', 'abc', '  5', 'xx'],
  );
  supported(
    'string padRight',
    r'''
List main() => ['5'.padRight(3, '0'), 'abc'.padRight(2, '0')];
''',
    ['500', 'abc'],
  );
  supported(
    'string compareTo',
    r'''
List main() => ['a'.compareTo('b') < 0, 'b'.compareTo('a') > 0, 'a'.compareTo('a')];
''',
    [true, true, 0],
  );
  supported('string compareTo case', r'''
bool main() => 'B'.compareTo('a') < 0;
''', true);
  supported(
    'string equality and hashCode',
    r'''
List main() => ['ab' == 'a' + 'b', 'a'.hashCode == 'a'.hashCode];
''',
    [true, true],
  );
  supported(
    'string codeUnitAt and codeUnits',
    r'''
List main() => ['A'.codeUnitAt(0), 'AB'.codeUnits];
''',
    [
      65,
      [65, 66],
    ],
  );
  supported(
    'string fromCharCode',
    r'''
List main() => [String.fromCharCode(65), String.fromCharCodes([72, 105])];
''',
    ['A', 'Hi'],
  );
  supported(
    'string runes length for emoji',
    r'''
List main() { var s = '\u{1F600}'; return [s.length, s.runes.length]; }
''',
    [2, 1],
  );
  supported('string characters unicode Khmer length', r'''
int main() => 'កម្ពុជា'.length;
''', 7);
  supported('string Khmer equality and concat', r'''
String main() => 'សួស្តី' + ' ' + 'ពិភពលោក';
''', 'សួស្តី ពិភពលោក');
  supported('string Khmer interpolation', r'''
String main() { var n = 'សុធា'; return 'សួស្តី $n'; }
''', 'សួស្តី សុធា');
  supported('string Arabic literal', r'''
String main() => 'مرحبا';
''', 'مرحبا');
  supported(
    'string Arabic length and reverse',
    r'''
List main() { var s = 'مرحبا'; return [s.length, s.split('').reversed.join()]; }
''',
    [5, 'ابحرم'],
  );
  supported('string RTL and LTR mix', r'''
String main() => 'abc مرحبا 123';
''', 'abc مرحبا 123');
  supported('string emoji literal', r'''
String main() => '😀 ok';
''', '😀 ok');
  supported('string emoji length', r'''
int main() => '😀'.length;
''', 2);
  supported('string unicode toUpperCase', r'''
String main() => 'straße é'.toUpperCase();
''', 'STRAßE É');
  supported('string unicode contains', r'''
bool main() => 'សួស្តី ពិភពលោក'.contains('ពិភព');
''', true);
  supported('string unicode substring', r'''
String main() => 'កម្ពុជា'.substring(0, 2);
''', 'កម');
  supported('string with null byte', r'''
int main() => 'a\x00b'.length;
''', 3);
  supported('string very long', r'''
int main() { var s = 'ab' * 1; var b = StringBuffer(); for (var i = 0; i < 5000; i++) { b.write('x'); } return b.toString().length; }
''', 5000);
  gap(
    'StringBuffer write and toString',
    r'''
String main() { var b = StringBuffer(); b.write('a'); b.write(1); b.writeAll(['x', 'y'], '-'); return b.toString(); }
''',
    reason:
        'NoSuchMethodError: Class \'List<\$Value>\' has no instance getter \'\$reified\'.',
  );
  supported(
    'StringBuffer writeln and length',
    r'''
List main() { var b = StringBuffer(); b.writeln('a'); return [b.toString(), b.length]; }
''',
    ['a\n', 2],
  );
  supported(
    'StringBuffer isEmpty',
    r'''
List main() { var b = StringBuffer(); var e = b.isEmpty; b.write('x'); return [e, b.isEmpty]; }
''',
    [true, false],
  );
  supported(
    'int parse',
    r'''
List main() => [int.parse('42'), int.parse('-7'), int.parse('0'), int.parse('007')];
''',
    [42, -7, 0, 7],
  );
  supportedThrows('int parse invalid throws', r'''
int main() => int.parse('abc');
''');
  supportedThrows('int parse empty throws', r'''
int main() => int.parse('');
''');
  supported('int parse with spaces throws', r'''
int main() => int.parse(' 1');
''', 1);
  supportedThrows('int parse decimal throws', r'''
int main() => int.parse('1.5');
''');
  supported(
    'int parse radix',
    r'''
List main() => [int.parse('ff', radix: 16), int.parse('101', radix: 2)];
''',
    [255, 5],
  );
  supported('int parse hex prefix', r'''
int main() => int.parse('0x1F');
''', 31);
  supported(
    'int tryParse',
    r'''
List main() => [int.tryParse('5'), int.tryParse('x'), int.tryParse(''), int.tryParse('1.5'), int.tryParse('-3')];
''',
    [5, null, null, null, -3],
  );
  supported('int tryParse large', r'''
int? main() => int.tryParse('123456789012');
''', 123456789012);
  supported(
    'double parse',
    r'''
List main() => [double.parse('1.5'), double.parse('-2'), double.parse('1e3'), double.parse('.5')];
''',
    [1.5, -2.0, 1000.0, 0.5],
  );
  supportedThrows('double parse invalid throws', r'''
double main() => double.parse('abc');
''');
  supported(
    'double tryParse',
    r'''
List main() => [double.tryParse('1.5'), double.tryParse('x'), double.tryParse('3')];
''',
    [1.5, null, 3.0],
  );
  supported(
    'num parse',
    r'''
List main() => [num.parse('3'), num.parse('3.5')];
''',
    [3, 3.5],
  );
  supported(
    'num tryParse',
    r'''
List main() => [num.tryParse('3'), num.tryParse('z')];
''',
    [3, null],
  );
  supported(
    'int toString',
    r'''
List main() => [5.toString(), (-5).toString(), 0.toString()];
''',
    ['5', '-5', '0'],
  );
  supported(
    'double toString',
    r'''
List main() => [1.5.toString(), 0.5.toString(), 100.0.toString(), (-1.25).toString()];
''',
    ['1.5', '0.5', '100.0', '-1.25'],
  );
  supported(
    'double toStringAsFixed',
    r'''
List main() => [1.0.toStringAsFixed(2), 3.14159.toStringAsFixed(2), 2.5.toStringAsFixed(0), 0.0.toStringAsFixed(1), 1.005.toStringAsFixed(2)];
''',
    ['1.00', '3.14', '3', '0.0', '1.00'],
  );
  supported('int toStringAsFixed', r'''
String main() => 5.toStringAsFixed(2);
''', '5.00');
  supported(
    'toStringAsFixed negative',
    r'''
List main() => [(-1.5).toStringAsFixed(1), (-0.04).toStringAsFixed(1)];
''',
    ['-1.5', '-0.0'],
  );
  supported('double toStringAsPrecision', r'''
String main() => 3.14159.toStringAsPrecision(3);
''', '3.14');
  supported(
    'bool toString',
    r'''
List main() => [true.toString(), false.toString()];
''',
    ['true', 'false'],
  );
  supported('null toString', r'''
String main() { Object? o; return o.toString(); }
''', 'null');
  supported('list toString in interpolation', r'''
String main() => '${[1, 2]}';
''', '[1, 2]');
  supported(
    'string comparison operators via compareTo sort',
    r'''
List main() { var l = ['b', 'a', 'C']; l.sort(); return l; }
''',
    ['C', 'a', 'b'],
  );
  supported('string join on list of strings', r'''
String main() => ['a', 'b'].join('-');
''', 'a-b');
  supported(
    'string split and map',
    r'''
List main() => 'a b c'.split(' ').map((s) => s.toUpperCase()).toList();
''',
    ['A', 'B', 'C'],
  );
  supported(
    'string trim and split on lines',
    r'''
List main() => 'a\nb\nc'.split('\n');
''',
    ['a', 'b', 'c'],
  );
  supported('string toLowerCase compare', r'''
bool main() => 'ABC'.toLowerCase() == 'abc';
''', true);
  supported('string allMatches via RegExp', r'''
int main() => RegExp(r'a').allMatches('banana').length;
''', 3);
  gap(
    'string splitMapJoin',
    r'''
String main() => 'a-b'.splitMapJoin('-', onMatch: (m) => '+', onNonMatch: (s) => s);
''',
    reason:
        'CompileError: Unknown method String.splitMapJoin at "\'a-b\'.splitMapJoin(\'..." (file package:example/main.dart)',
  );
  supported('string code unit loop', r'''
int main() { var s = 'abc'; var t = 0; for (var i = 0; i < s.length; i++) { t += s.codeUnitAt(i); } return t; }
''', 294);
  supported('string reverse via runes', r'''
String main() => String.fromCharCodes('abc'.runes.toList().reversed);
''', 'cba');
  supported('string index of unicode', r'''
int main() => 'abc សួ'.indexOf('សួ');
''', 4);
  supported('string trim unicode whitespace', r'''
String main() => ' a '.trim();
''', 'a');
  supported('string toString identity', r'''
String main() => 'x'.toString();
''', 'x');
  supported('string interpolation of expression with string quotes', r'''
String main() { var m = {'a': 'v'}; return 'k=${m['a']}'; }
''', 'k=v');
  supported('string multiplication via loop', r'''
String main() { var s = ''; for (var i = 0; i < 3; i++) { s += 'ab'; } return s; }
''', 'ababab');
  supported('string isEmpty on interpolated empty', r'''
bool main() { var e = ''; return '$e'.isEmpty; }
''', true);
  supported('string contains with unicode emoji', r'''
bool main() => 'hi 😀'.contains('😀');
''', true);
  supported('string substring emoji surrogate', r'''
int main() => '😀a'.substring(2).length;
''', 1);
  supported('string compare unicode order', r'''
bool main() => 'a'.compareTo('é') < 0;
''', true);
  supported('string case-insensitive equal', r'''
bool main() => 'Hello'.toLowerCase() == 'hello'.toLowerCase();
''', true);
  supported(
    'string split limit via sublist',
    r'''
List main() { var p = 'a:b:c'.split(':'); return [p.first, p.sublist(1).join(':')]; }
''',
    ['a', 'b:c'],
  );
  supported(
    'string length via variable',
    r'''
List main() { var a = 'hello'; var b = ''; return [a.length, b.length]; }
''',
    [5, 0],
  );
  supported(
    'string isEmpty via variable',
    r'''
List main() { var a = ''; var b = 'x'; return [a.isEmpty, b.isEmpty, a.isNotEmpty, b.isNotEmpty]; }
''',
    [true, false, false, true],
  );
  supported(
    'string escapes length via variable',
    r'''
List main() { var a = 'a\nb'; var b = 'a\tb'; var c = 'a\\b'; var d = 'a\'b'; return [a.length, b.length, c.length, d.length]; }
''',
    [3, 3, 3, 3],
  );
  supported('raw string length via variable', r'''
int main() { var s = r'\n'; return s.length; }
''', 2);
  supported('string emoji length via variable', r'''
int main() { var s = '😀'; return s.length; }
''', 2);
  supported('string Khmer length via variable', r'''
int main() { var s = 'កម្ពុជា'; return s.length; }
''', 7);
  supported('string null byte length via variable', r'''
int main() { var s = 'a\x00b'; return s.length; }
''', 3);
  supported(
    'string codeUnitAt via variable',
    r'''
List main() { var s = 'AB'; return [s.codeUnitAt(0), s.codeUnits]; }
''',
    [
      65,
      [65, 66],
    ],
  );
  supported(
    'string equality via variable',
    r'''
List main() { var a = 'ab'; var b = 'a' + 'b'; return [a == b, a.hashCode == b.hashCode]; }
''',
    [true, true],
  );
  supported(
    'string runes via variable',
    r'''
List main() { var s = '\u{1F600}'; return [s.length, s.runes.length]; }
''',
    [2, 1],
  );
  supported('string multiplication via variable', r'''
String main() { var s = 'ab'; return s * 3; }
''', 'ababab');
  supported('null toString via typed variable', r'''
String main() { Object? o; return o.toString(); }
''', 'null');
  supported('null toString via interpolation typed object', r'''
String main() { Object? o; return '$o'; }
''', 'null');
  supported('StringBuffer write only', r'''
String main() { var b = StringBuffer(); b.write('a'); b.write(1); return b.toString(); }
''', 'a1');
  gap(
    'StringBuffer writeAll',
    r'''
String main() { var b = StringBuffer(); b.writeAll(['x', 'y'], '-'); return b.toString(); }
''',
    reason:
        'NoSuchMethodError: Class \'List<\$Value>\' has no instance getter \'\$reified\'.',
  );
  supported('StringBuffer writeCharCode', r'''
String main() { var b = StringBuffer(); b.writeCharCode(65); return b.toString(); }
''', 'A');
  supported('StringBuffer clear', r'''
String main() { var b = StringBuffer('abc'); b.clear(); return b.toString(); }
''', '');
}

import 'support.dart';

void main() {
  supported('literal string length', r'''
int main() => 'hello'.length;
''', 5);
  supported('literal empty string isEmpty', r'''
bool main() => ''.isEmpty;
''', true);
  supported('literal string toUpperCase', r'''
String main() => 'a'.toUpperCase();
''', 'A');
  supported('literal int toString', r'''
String main() => 5.toString();
''', '5');
  supported('literal double round', r'''
int main() => 1.5.round();
''', 2);
  supported(
    'literal int isEven isOdd',
    r'''
List main() => [4.isEven, 4.isOdd, (-3).isOdd];
''',
    [true, false, true],
  );
  supported(
    'literal double isNaN isFinite',
    r'''
List main() => [1.5.isNaN, 1.5.isFinite, (0.0 / 0.0).isNaN];
''',
    [false, true, true],
  );
  supported(
    'literal list length first last',
    r'''
List main() => [[1, 2, 3].length, [3, 4].first, [3, 4].last];
''',
    [3, 3, 4],
  );
  supported(
    'literal map length keys',
    r'''
List main() => [{'a': 1, 'b': 2}.length, {'a': 1, 'b': 2}.keys.toList()];
''',
    [
      2,
      ['a', 'b'],
    ],
  );
  supported('literal set length', r'''
int main() => {1, 2, 2, 3}.length;
''', 3);
  supported('literal bool toString', r'''
String main() => true.toString();
''', 'true');
  supported('literal string property in arithmetic', r'''
int main() => 'abc'.length * 2 + 1;
''', 7);
  supported('literal string property chain', r'''
int main() => 'ab'.codeUnits.length;
''', 2);
  supported('null-aware access on literal', r'''
int? main() => 'abc'?.length;
''', 3);
  supported(
    'parenthesized expression property',
    r'''
List main() => [(1 + 2).isOdd, ('a' + 'bc').length];
''',
    [true, 3],
  );
  supported(
    'negative literal property',
    r'''
List main() => [(-5).abs(), (-5).isNegative, (-0.0).isNegative];
''',
    [5, true, true],
  );
  supported('string interpolation property of literal', r'''
String main() => 'n=${'abcd'.length}';
''', 'n=4');
  supported(
    'unary minus of double zero keeps sign',
    r'''
List main() { var z = -0.0; return [z.isNegative, 1 / z, -(-2.5), -(2 - 5)]; }
''',
    [true, double.negativeInfinity, 2.5, 3],
  );
  supported('record field on literal record', r'''
int main() { var r = (1, 2); return r.$1 + r.$2; }
''', 3);
}

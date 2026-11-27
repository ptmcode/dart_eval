import 'support.dart';

void main() {
  supported('ternary three deep first branch', r'''
int main() { var n = 1; return n < 3 ? 1 : n < 10 ? 2 : n < 20 ? 3 : 4; }
''', 1);
  supported('ternary three deep last branch', r'''
int main() { var n = 50; return n < 3 ? 1 : n < 10 ? 2 : n < 20 ? 3 : 4; }
''', 4);
  supported('ternary nested in then branch', r'''
int main() { var a = 1; var b = 5; return a == 1 ? (b > 3 ? 10 : 20) : 30; }
''', 10);
  supported('ternary nested in then branch false inner', r'''
int main() { var a = 1; var b = 1; return a == 1 ? (b > 3 ? 10 : 20) : 30; }
''', 20);
  supported('ternary in condition of ternary', r'''
int main() { var a = 2; return (a > 1 ? true : false) ? 7 : 8; }
''', 7);
  supported('ternary strings nested', r'''
String main() { var n = 5; return n < 3 ? 'low' : n < 10 ? 'mid' : 'high'; }
''', 'mid');
  supported('two sibling ternaries in one expression', r'''
int main() { var n = 5; return (n < 3 ? 1 : 2) + (n < 10 ? 10 : 20); }
''', 12);
  supported('ternary result used in interpolation', r'''
String main() { var n = 5; return 'v=${n < 3 ? 'a' : n < 9 ? 'b' : 'c'}'; }
''', 'v=b');
  gap(
    'ternary with null branch nested',
    r'''
int? main() { var n = 5; return n < 3 ? 1 : n < 4 ? 2 : null; }
''',
    reason:
        r'''dart_eval runtime exception: type 'Null' is not a subtype of type 'int' in type cast''',
  ); // real Dart: null
  supported('ternary mixed int double nested', r'''
num main() { var n = 5; return n < 3 ? 1 : n < 10 ? 2.5 : 3; }
''', 2.5);
}

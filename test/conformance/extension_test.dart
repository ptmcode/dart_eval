import 'support.dart';

void main() {
  supported(
    'extension getter and method on String',
    r'''
extension StringX on String { int get twice => length * 2; String shout() => toUpperCase() + '!'; } List main() => ['ab'.twice, 'hi'.shout()];
''',
    [4, 'HI!'],
  );
  supported('unnamed extension on int', r'''
extension on int { int double() => this * 2; } int main() => 4.double();
''', 8);
  supported(
    'extension method with arguments',
    r'''
extension IntX on int { int addTo(int other) => this + other; int clampTo(int lo, int hi) => this < lo ? lo : (this > hi ? hi : this); } List main() => [3.addTo(4), 15.clampTo(0, 10), (-5).clampTo(0, 10)];
''',
    [7, 10, 0],
  );
  supported(
    'extension on variable receiver',
    r'''
extension IntX on int { bool get isBig => this > 100; } List main() { var a = 5; var b = 500; return [a.isBig, b.isBig]; }
''',
    [false, true],
  );
  supported(
    'extension on List with generic element',
    r'''
extension ListX<T> on List<T> { T? get second => length > 1 ? this[1] : null; int get count => length; } List main() => [[1, 2, 3].second, <String>[].second, ['a'].count];
''',
    [2, null, 1],
  );
  supported('extension on user class', r'''
class P { int x; P(this.x); } extension PX on P { int get plus1 => x + 1; P scaled(int k) => P(x * k); } int main() => P(3).scaled(4).plus1;
''', 13);
  supported('extension calls other extension member implicitly', r'''
extension S on String { String get shout => up() + '!'; String up() => toUpperCase(); } String main() => 'a'.shout;
''', 'A!');
  supported(
    'extension on double and bool',
    r'''
extension D on double { double half() => this / 2; } extension B on bool { int get asInt => this ? 1 : 0; } List main() => [5.0.half(), true.asInt, false.asInt];
''',
    [2.5, 1, 0],
  );
  supported(
    'class member wins over extension',
    r'''
class A { String hi() => 'class'; } extension X on A { String hi() => 'ext'; String other() => 'o'; } List main() => [A().hi(), A().other()];
''',
    ['class', 'o'],
  );
  supported('extension used inside class method', r'''
extension IntX on int { int get sq => this * this; } class C { int f(int v) => v.sq + 1; } int main() => C().f(4);
''', 17);
  supported('extension on nullable-free num subtype', r'''
extension N on num { String get label => 'n$this'; } String main() => 3.label;
''', 'n3');
  supported('extension returns string used in interpolation', r'''
extension IntX on int { String get ordinal => '${this}th'; } String main() => 'pos ${7.ordinal}';
''', 'pos 7th');
  supported('extension method chained', r'''
extension S on String { String twiceS() => this + this; } String main() => 'ab'.twiceS().twiceS();
''', 'abababab');
  supported('extension on map', r'''
extension M on Map<String, int> { int get total { var t = 0; for (final v in values) { t += v; } return t; } } int main() => {'a': 1, 'b': 2}.total;
''', 3);
  supported('extension async method', r'''
extension F on int { Future<int> later() async => this + 1; } Future<int> main() async => await 4.later();
''', 5);
  supported(
    'extension with named and optional parameters',
    r'''
extension S on String { String wrap({String l = '[', String r = ']'}) => l + this + r; String pad([int n = 2]) => this.padLeft(n + length); } List main() => ['x'.wrap(), 'x'.wrap(l: '<', r: '>'), 'x'.pad(), 'x'.pad(1)];
''',
    ['[x]', '<x>', '  x', ' x'],
  );
  supported('extension getter on enum', r'''
enum C { a, b } extension CX on C { String get label => name.toUpperCase(); } String main() => C.b.label;
''', 'B');
}

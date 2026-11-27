import 'support.dart';

void main() {
  supported(
    'generic class stores and returns value',
    r'''
class Box<T> { T v; Box(this.v); T get() => v; } List main() { var a = Box('a'); var b = Box<int>(5); return [a.get(), b.get() + 1]; }
''',
    ['a', 6],
  );
  supported(
    'generic class two type params swap',
    r'''
class Pair<A, B> { final A a; final B b; Pair(this.a, this.b); Pair<B, A> swap() => Pair(b, a); } List main() { var p = Pair(1, 'x').swap(); return [p.a, p.b]; }
''',
    ['x', 1],
  );
  supported('generic class with bound', r'''
class Box<T extends num> { T v; Box(this.v); T twice() => v; } num main() => Box<int>(4).twice();
''', 4);
  supported(
    'generic stack',
    r'''
class Stack<T> { final List<T> _l = []; void push(T x) { _l.add(x); } T pop() => _l.removeLast(); bool get isEmpty => _l.isEmpty; } List main() { var s = Stack<int>(); s.push(1); s.push(2); return [s.pop(), s.pop(), s.isEmpty]; }
''',
    [2, 1, true],
  );
  supported(
    'generic function identity with many types',
    r'''
T id<T>(T v) => v; List main() { return [id<int>(3), id('x'), id(2.5), id([1, 2]), id(true), id(null)]; }
''',
    [
      3,
      'x',
      2.5,
      [1, 2],
      true,
      null,
    ],
  );
  supported('generic function result used in arithmetic', r'''
T id<T>(T v) => v; int main() { int a = id(5); return a + 1; }
''', 6);
  supported(
    'generic function returning list of T',
    r'''
List<T> twice<T>(T x) => [x, x]; List main() => twice(4);
''',
    [4, 4],
  );
  gap(
    'generic function with function argument',
    r'''
R apply<T, R>(T v, R Function(T) f) => f(v); int main() => apply(3, (int x) => x * 2);
''',
    reason:
        r'''dart_eval runtime exception: Invalid argument(s): FunctionPtr: Cannot invoke function with the given arguments''',
  ); // real Dart: 6
  supported('generic method in non generic class', r'''
class A { T pick<T>(T a, T b) => b; } int main() => A().pick<int>(1, 2);
''', 2);
  supported('generic class method with generic parameter', r'''
class Box<T> { T v; Box(this.v); R map<R>(R Function(T) f) => f(v); } int main() => Box(4).map((x) => x + 1);
''', 5);
  supported('generic class extends generic class', r'''
class Base<T> { T v; Base(this.v); } class Sub extends Base<int> { Sub(int x) : super(x); int plus() => v + 1; } int main() => Sub(4).plus();
''', 5);
  supported('generic class implements generic interface', r'''
abstract class Repo<T> { T get(); } class IntRepo implements Repo<int> { int get() => 3; } int main() => IntRepo().get();
''', 3);
  supported('generic static method', r'''
class U { static T first<T>(List<T> l) => l.first; } String main() => U.first(['a', 'b']);
''', 'a');
  supported(
    'generic nullable type parameter',
    r'''
class Opt<T> { T? v; Opt(this.v); bool get has => v != null; } List main() => [Opt<int>(null).has, Opt<int>(1).has];
''',
    [false, true],
  );
  supported('generic list of generic class', r'''
class Box<T> { T v; Box(this.v); } int main() { var l = [Box(1), Box(2)]; return l[0].v + l[1].v; }
''', 3);
  supported('generic function with bound', r'''
T maxOf<T extends num>(T a, T b) => a > b ? a : b; int main() => maxOf(3, 8);
''', 8);
}

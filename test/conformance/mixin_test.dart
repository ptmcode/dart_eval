import 'support.dart';

void main() {
  supported(
    'mixin field getter and method',
    r'''
mixin M { int x = 3; int get dbl => x * 2; String hi() => 'hi'; } class A with M { } List main() { var a = A(); return [a.dbl, a.x, a.hi()]; }
''',
    [6, 3, 'hi'],
  );
  supported('class used as mixin via with', r'''
mixin class M { int count = 0; void inc() { count++; } } class A with M { } int main() { var a = A(); a.inc(); a.inc(); return a.count; }
''', 2);
  supported(
    'mixin with superclass and own override',
    r'''
class B { int y = 1; String hi() => 'b'; } mixin M { int x = 3; String hi() => 'm'; } class A extends B with M { } List main() { var a = A(); return [a.x, a.y, a.hi()]; }
''',
    [3, 1, 'm'],
  );
  supported('class own member wins over mixin', r'''
mixin M { String hi() => 'm'; } class A with M { String hi() => 'a'; } String main() => A().hi();
''', 'a');
  supported('later mixin wins over earlier', r'''
mixin M1 { String hi() => 'one'; } mixin M2 { String hi() => 'two'; } class A with M1, M2 { } String main() => A().hi();
''', 'two');
  supported('two mixins combine members', r'''
mixin M1 { int a = 1; } mixin M2 { int b = 2; } class A with M1, M2 { int sum() => a + b; } int main() => A().sum();
''', 3);
  supported('mixin calls class method', r'''
mixin Greets { String greet() => 'hello ' + name(); String name(); } class P with Greets { String name() => 'bob'; } String main() => P().greet();
''', 'hello bob');
  supported('mixin on clause uses base member', r'''
class Base { int v = 5; } mixin M on Base { int twice() => v * 2; } class A extends Base with M { } int main() => A().twice();
''', 10);
  supported('mixin with constructor class', r'''
mixin M { int count = 0; void inc() { count++; } } class A with M { int start; A(this.start); int total() { inc(); return start + count; } } int main() => A(10).total();
''', 11);
  supported('mixin fields independent per instance', r'''
mixin M { List<int> items = []; } class A with M { } int main() { var a = A(); var b = A(); a.items.add(1); return b.items.length; }
''', 0);
  supported(
    'mixin is check',
    r'''
mixin M { } class A with M { } List main() { var a = A(); return [a is M, a is A]; }
''',
    [true, true],
  );
  supported('mixin getter setter', r'''
mixin M { int _v = 0; int get v => _v; set v(int n) { _v = n; } } class A with M { } int main() { var a = A(); a.v = 7; return a.v; }
''', 7);
  supported('mixin method calls super method of class chain', r'''
class B { String hi() => 'b'; } mixin M on B { String hello() => 'm' + hi(); } class A extends B with M { } String main() => A().hello();
''', 'mb');
  supported('mixin class keyword', r'''
mixin class M { int x = 4; } class A with M { } int main() => A().x;
''', 4);
  supported('abstract mixin method implemented by class', r'''
mixin M { int run() => compute() + 1; int compute(); } class A with M { int compute() => 41; } int main() => A().run();
''', 42);
}

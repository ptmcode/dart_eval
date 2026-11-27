import 'support.dart';

void main() {
  supported(
    'subclass without constructor inherits parent field initializer',
    r'''
class A { int x = 5; } class B extends A { } int main() { return B().x; }
''',
    5,
  );
  supported('subclass without constructor has own field initializer too', r'''
class A { int x = 5; } class B extends A { int y = 2; } int main() { var b = B(); return b.x + b.y; }
''', 7);
  supported('subclass with empty explicit constructor', r'''
class A { int x = 5; } class B extends A { B(); } int main() { return B().x; }
''', 5);
  supported(
    'subclass with constructor body and parent without constructor',
    r'''
class A { int x = 5; } class B extends A { int y = 0; B() { y = x + 1; } } int main() { return B().y; }
''',
    6,
  );
  supported(
    'subclass with explicit super call and parent without constructor',
    r'''
class A { int x = 5; } class B extends A { B() : super(); } int main() { return B().x; }
''',
    5,
  );
  supported('three levels none declare a constructor', r'''
class A { int x = 5; } class B extends A { } class C extends B { int z = 1; } int main() { var c = C(); return c.x + c.z; }
''', 6);
  supported('parent getter reads inherited initializer', r'''
class A { int x = 5; int get dbl => x * 2; } class B extends A { } int main() { return B().dbl; }
''', 10);
  supported('implicit super uses parent optional positional default', r'''
class A { int x; A([this.x = 4]); } class B extends A { B(); } int main() { return B().x; }
''', 4);
  supported(
    'implicit default constructor uses parent optional positional default',
    r'''
class A { int x; A([this.x = 4]); } class B extends A { } int main() { return B().x; }
''',
    4,
  );
  supported(
    'implicit default constructor uses parent optional named default',
    r'''
class A { int x; A({this.x = 4}); } class B extends A { } int main() { return B().x; }
''',
    4,
  );
  supported('subclass forwards named super argument', r'''
class A { int x; A({this.x = 4}); } class B extends A { B({int x = 8}) : super(x: x); } int main() { return B().x; }
''', 8);
  supported('subclass override calls super method', r'''
class A { String hi() => 'a'; } class B extends A { String hi() => super.hi() + 'b'; } String main() { return B().hi(); }
''', 'ab');
  supported('list field initializer is per instance in subclass', r'''
class A { List<int> l = []; } class B extends A { } int main() { var a = B(); var b = B(); a.l.add(1); return b.l.length; }
''', 0);
  supported(
    'is checks across implicit constructors',
    r'''
class A { } class B extends A { } List main() { var b = B(); return [b is A, b is B, A() is B]; }
''',
    [true, true, false],
  );
}

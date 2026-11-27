import 'support.dart';

void main() {
  supported('continue skips body locals in nested block', r'''
int main() { var s = 0; for (var i = 0; i < 6; i++) { var k = i * 2; if (k == 4) continue; s += k; } var z = 1; return s + z; }
''', 27);
  supported('continue inside switch inside loop', r'''
int main() { var s = 0; for (var i = 0; i < 6; i++) { switch (i) { case 2: continue; case 4: break; default: s += i; } s += 100; } return s; }
''', 509);
  supported('continue in nested loops and do-while', r'''
int main() { var s = 0; var i = 0; do { i++; for (var j = 0; j < 3; j++) { if (j == 1) continue; s += j; } if (i == 2) continue; s += 10; } while (i < 3); return s; }
''', 26);
  supported('labeled continue on do-while from for-in', r'''
int main() { var s = 0; a: do { for (var x in [1,2,3]) { if (x == 2) continue a; s += x; } } while (s < 1); return s; }
''', 1);
  supported('labeled break and continue through three loops', r'''
int main() { var s = 0; o: for (var i = 0; i < 3; i++) { for (var x in [1,2,3]) { while (true) { if (x == 2) continue o; if (i == 2) break o; s += x; break; } } } var z = 3; return s + z; }
''', 5);
  supported('continue in if else chain', r'''
int main() { var s = 0; for (var i = 0; i < 5; i++) { if (i == 1) { continue; } else if (i == 3) { continue; } s += i; } return s; }
''', 6);
  supported('continue after assignment that changes boxing', r'''
int main() { var s = 0; var x = 1; for (var i = 0; i < 5; i++) { if (i == 1) { x = 2.5.toInt(); continue; } s += x; } return s; }
''', 7);
  supported('continue inside try in loop', r'''
int main() { var s = 0; for (var i = 0; i < 5; i++) { try { if (i == 1) continue; s += i; } catch (e) { } } return s; }
''', 9);
  supported('break in for then new locals keep right slots', r'''
int main() { var s = 0; for (var i = 0; i < 6; i++) { if (i == 3) break; s += i; } var z = 100; var y = 7; return z + s + y; }
''', 110);
  supported('break in for-in then new locals keep right slots', r'''
int main() { var s = 0; for (var x in [1, 2, 3, 4]) { if (x == 3) break; s += x; } var z = 100; var y = 7; return z + s + y; }
''', 110);
  supported('continue in while then new locals', r'''
int main() { var i = 0; var s = 0; while (i < 6) { i++; if (i % 2 == 0) continue; s += i; } var z = 5; return s + z; }
''', 14);
  supported('labeled continue on while with counter', r'''
int main() { var i = 0; var c = 0; outer: while (i < 4) { i++; var j = 0; while (j < 4) { j++; if (j == 2) continue outer; c++; } } return c; }
''', 4);
  supported('continue as the first statement', r'''
int main() { var s = 0; for (var i = 0; i < 4; i++) { continue; } return s; }
''', 0);
  supported('two labels on one loop', r'''
int main() { var c = 0; a: b: for (var i = 0; i < 3; i++) { for (var j = 0; j < 3; j++) { if (j == 1) continue b; c++; } } return c; }
''', 3);
}
